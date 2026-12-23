const { MongoClient } = require("mongodb");
const client = new MongoClient("mongodb://localhost:27017");
async function reserveStock() {
    await client.connect();
    const db = client.db("RetailDB");
    const products = db.collection("products");
    const productId = 201;
    const quantity = 5;
    try {
        const result = await products.updateOne(
            {
                productId: productId,
                stockQuantity: { $gte: quantity }
            },
            {
                $inc: {
                    stockQuantity: -quantity
                }
            }
        );
        if (result.modifiedCount === 1) {
            console.log("Stock reserved successfully.");
        } else {
            console.log("Insufficient stock or product not found.");
        }
        const product = await products.findOne({
            productId: productId
        });
        console.log("Available stock:", product?.stockQuantity);
    } catch (error) {
        console.log("Stock reservation failed:", error.message);
    } finally {
        await client.close();
    }
}
reserveStock();