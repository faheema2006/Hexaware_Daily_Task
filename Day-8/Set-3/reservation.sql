DECLARE @CustomerID INT = 101;
DECLARE @ProductID INT = 201;
DECLARE @Quantity INT = 5;
DECLARE @OrderID INT;
DECLARE @UnitPrice DECIMAL(10,2);
BEGIN TRY
    BEGIN TRAN;
    IF @Quantity <= 0
        THROW 50001, 'Quantity must be greater than zero.', 1;
    IF NOT EXISTS (
        SELECT 1
        FROM products WITH (UPDLOCK, HOLDLOCK)
        WHERE product_id = @ProductID
          AND stock_quantity >= @Quantity
    )
        THROW 50002, 'Insufficient stock or product not found.', 1;
    SELECT @UnitPrice = unit_price
    FROM products
    WHERE product_id = @ProductID;
    UPDATE products
    SET stock_quantity = stock_quantity - @Quantity
    WHERE product_id = @ProductID
      AND stock_quantity >= @Quantity;
    IF @@ROWCOUNT = 0
        THROW 50003, 'Stock reservation failed.', 1;
    INSERT INTO orders
    (
        customer_id,
        order_date,
        order_status,
        total_amount
    )
    VALUES
    (
        @CustomerID,
        GETDATE(),
        'Reserved',
        @Quantity * @UnitPrice
    );
    SET @OrderID = SCOPE_IDENTITY();
    INSERT INTO order_items
    (
        order_id,
        product_id,
        quantity,
        unit_price
    )
    VALUES
    (
        @OrderID,
        @ProductID,
        @Quantity,
        @UnitPrice
    );
    COMMIT;
    PRINT 'Stock reserved and order created successfully.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK;
    PRINT ERROR_MESSAGE();
    THROW;
END CATCH;
DECLARE @TestProductID INT = 201;
DECLARE @TestQuantity INT = 999999;
DECLARE @StockBefore INT;
SELECT @StockBefore = stock_quantity
FROM products
WHERE product_id = @TestProductID;
BEGIN TRY
    BEGIN TRAN;
    UPDATE products
    SET stock_quantity = stock_quantity - @TestQuantity
    WHERE product_id = @TestProductID
      AND stock_quantity >= @TestQuantity;
    IF @@ROWCOUNT = 0
        THROW 50004, 'Insufficient stock. Reservation cancelled.', 1;
    INSERT INTO orders
    (
        customer_id,
        order_date,
        order_status,
        total_amount
    )
    VALUES
    (
        101,
        GETDATE(),
        'Reserved',
        100.00
    );
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK;

    PRINT ERROR_MESSAGE();
END CATCH;
SELECT
    @StockBefore AS stock_before,
    stock_quantity AS stock_after,
    CASE
        WHEN @StockBefore = stock_quantity
        THEN 'Rollback successful - stock unchanged'
        ELSE 'Stock changed'
    END AS rollback_result
FROM products
WHERE product_id = @TestProductID;