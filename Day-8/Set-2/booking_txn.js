const { MongoClient } = require("mongodb");
const client = new MongoClient(
    "mongodb://localhost:27017/?replicaSet=rs0"
);
async function bookSeat() {
    await client.connect();
    const db = client.db("AirlineDB");
    const seats = db.collection("seats");
    const bookings = db.collection("bookings");
    const session = client.startSession();
    const flightId = 101;
    const seatId = 501;
    const passengerId = 1001;
    const fare = 4500;
    try {
        await session.withTransaction(async () => {
            if (fare <= 0) {
                throw new Error("Invalid fare amount.");
            }
            const seat = await seats.findOne(
                {
                    seatId: seatId,
                    flightId: flightId,
                    seatStatus: "Available"
                },
                { session }
            );
            if (!seat) {
                throw new Error("Seat is already booked or unavailable.");
            }
            const result = await seats.updateOne(
                {
                    seatId: seatId,
                    flightId: flightId,
                    seatStatus: "Available"
                },
                {
                    $set: {
                        seatStatus: "Booked"
                    }
                },
                { session }
            );
            if (result.modifiedCount !== 1) {
                throw new Error("Seat booking failed.");
            }
            await bookings.insertOne(
                {
                    flightId: flightId,
                    seatId: seatId,
                    passengerId: passengerId,
                    fare: fare,
                    bookingStatus: "Confirmed",
                    bookingDate: new Date()
                },
                { session }
            );
        });
        console.log("Seat booked successfully.");
    } catch (error) {
        console.log("Booking failed:", error.message);
        console.log("Transaction rolled back.");
    } finally {
        await session.endSession();
        await client.close();
    }
}
bookSeat();