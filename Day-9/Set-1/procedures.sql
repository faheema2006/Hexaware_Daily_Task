CREATE OR ALTER PROCEDURE usp_PlaceOrder
    @CustomerID INT,
    @ProductID INT,
    @Quantity INT,
    @OrderNumber INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        IF @Quantity <= 0
            THROW 50001, 'Quantity must be greater than zero.', 1;
        IF NOT EXISTS (
            SELECT 1
            FROM customers
            WHERE customer_id = @CustomerID
        )
            THROW 50002, 'Customer does not exist.', 1;
        IF NOT EXISTS (
            SELECT 1
            FROM products WITH (UPDLOCK, HOLDLOCK)
            WHERE product_id = @ProductID
              AND stock_quantity >= @Quantity
        )
            THROW 50003, 'Product unavailable or insufficient stock.', 1;
        DECLARE @Price DECIMAL(10,2);
        SELECT @Price = selling_price
        FROM products
        WHERE product_id = @ProductID;
        INSERT INTO orders
        (
            order_number,
            customer_id,
            order_date,
            order_status
        )
        VALUES
        (
            CAST(ABS(CHECKSUM(NEWID())) AS BIGINT),
            @CustomerID,
            GETDATE(),
            'Placed'
        );
        SET @OrderNumber = SCOPE_IDENTITY();
        INSERT INTO order_items
        (
            order_id,
            product_id,
            quantity,
            unit_price
        )
        VALUES
        (
            @OrderNumber,
            @ProductID,
            @Quantity,
            @Price
        );
        UPDATE products
        SET stock_quantity = stock_quantity - @Quantity
        WHERE product_id = @ProductID
          AND stock_quantity >= @Quantity;
        IF @@ROWCOUNT = 0
            THROW 50004, 'Stock update failed.', 1;
        COMMIT;
        PRINT 'Order placed successfully.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK;
        SET @OrderNumber = NULL;
        THROW;
    END CATCH;
END;
GO
DECLARE @NewOrderNumber INT;
EXEC usp_PlaceOrder
    @CustomerID = 1,
    @ProductID = 101,
    @Quantity = 2,
    @OrderNumber = @NewOrderNumber OUTPUT;
SELECT @NewOrderNumber AS GeneratedOrderID;
GO
CREATE OR ALTER FUNCTION fn_OrderTotalWithTax
(
    @OrderID INT,
    @TaxRate DECIMAL(5,2)
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @Total DECIMAL(18,2);

    SELECT @Total =
        SUM(quantity * unit_price)
    FROM order_items
    WHERE order_id = @OrderID;
    RETURN ROUND(
        COALESCE(@Total, 0) * (1 + @TaxRate / 100.0),
        2
    );
END;
GO
SELECT
    order_id,
    dbo.fn_OrderTotalWithTax(order_id, 18) AS total_with_tax
FROM orders;
GO
CREATE OR ALTER FUNCTION fn_CustomerOrders
(
    @CustomerID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.order_id,
        o.order_number,
        o.order_date,
        o.order_status,
        SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.customer_id = @CustomerID
    GROUP BY
        o.order_id,
        o.order_number,
        o.order_date,
        o.order_status
);
GO
SELECT *
FROM dbo.fn_CustomerOrders(1);
GO