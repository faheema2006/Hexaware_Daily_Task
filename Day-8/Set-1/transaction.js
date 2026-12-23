const { MongoClient } = require("mongodb");
const client = new MongoClient("mongodb://localhost:27017/?replicaSet=rs0");
async function transferMoney() {
    await client.connect();
    const db = client.db("BankDB");
    const accounts = db.collection("accounts");
    const transactions = db.collection("transactions");
    const session = client.startSession();
    const fromAccount = 101;
    const toAccount = 102;
    const amount = 500;
    try {
        await session.withTransaction(async () => {
            if (amount <= 0) {
                throw new Error("Transfer amount must be greater than zero.");
            }
            if (fromAccount === toAccount) {
                throw new Error("Source and destination accounts must be different.");
            }
            const sender = await accounts.findOne(
                {
                    accountId: fromAccount,
                    status: "Active",
                    balance: { $gte: amount }
                },
                { session }
            );
            if (!sender) {
                throw new Error("Sender account is inactive or has insufficient balance.");
            }
            const receiver = await accounts.findOne(
                {
                    accountId: toAccount,
                    status: "Active"
                },
                { session }
            );
            if (!receiver) {
                throw new Error("Receiver account is inactive or does not exist.");
            }
            const debitResult = await accounts.updateOne(
                {
                    accountId: fromAccount,
                    status: "Active",
                    balance: { $gte: amount }
                },
                {
                    $inc: { balance: -amount }
                },
                { session }
            );
            if (debitResult.modifiedCount !== 1) {
                throw new Error("Debit failed.");
            }
            const creditResult = await accounts.updateOne(
                {
                    accountId: toAccount,
                    status: "Active"
                },
                {
                    $inc: { balance: amount }
                },
                { session }
            );
            if (creditResult.modifiedCount !== 1) {
                throw new Error("Credit failed.");
            }
            await transactions.insertOne(
                {
                    fromAccountId: fromAccount,
                    toAccountId: toAccount,
                    amount: amount,
                    type: "Transfer",
                    transactionDate: new Date()
                },
                { session }
            );
        });
        console.log("Transfer completed successfully.");
    } catch (error) {
        console.log("Transfer failed:", error.message);
        console.log("Transaction rolled back.");
    } finally {
        await session.endSession();
        await client.close();
    }
}
transferMoney();