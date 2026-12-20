use("BankBranchDB");

// Create a capped collection for bounded, append-oriented activity history.
if (!db.getCollectionNames().includes("CustomerActivityLogs")) {
  db.createCollection("CustomerActivityLogs", {
    capped: true,
    size: 1048576,
    max: 10000
  });
}

const logs = [
  { customerId: "CUST001", eventType: "login", eventTime: ISODate("2026-12-18T08:10:00Z"), channel: "mobile", details: "Successful mobile login" },
  { customerId: "CUST002", eventType: "login", eventTime: ISODate("2026-12-18T08:22:00Z"), channel: "web", details: "Successful web login" },
  { customerId: "CUST001", eventType: "balance_view", eventTime: ISODate("2026-12-18T08:25:00Z"), channel: "mobile", details: "Viewed account balance" },
  { customerId: "CUST003", eventType: "login", eventTime: ISODate("2026-12-18T09:05:00Z"), channel: "web", details: "Successful web login" },
  { customerId: "CUST001", eventType: "login", eventTime: ISODate("2026-12-18T11:40:00Z"), channel: "web", details: "Successful web login" },
  { customerId: "CUST004", eventType: "login", eventTime: ISODate("2026-12-18T12:15:00Z"), channel: "mobile", details: "Successful mobile login" },
  { customerId: "CUST002", eventType: "transfer", eventTime: ISODate("2026-12-18T13:00:00Z"), channel: "mobile", details: "Transfer initiated" },
  { customerId: "CUST001", eventType: "login", eventTime: ISODate("2026-12-19T07:55:00Z"), channel: "mobile", details: "Successful mobile login" },
  { customerId: "CUST005", eventType: "login", eventTime: ISODate("2026-12-19T08:30:00Z"), channel: "web", details: "Successful web login" },
  { customerId: "CUST001", eventType: "password_change", eventTime: ISODate("2026-12-19T09:10:00Z"), channel: "web", details: "Password changed" },
  { customerId: "CUST003", eventType: "login", eventTime: ISODate("2026-12-19T10:45:00Z"), channel: "mobile", details: "Successful mobile login" },
  { customerId: "CUST001", eventType: "login", eventTime: ISODate("2026-12-19T14:20:00Z"), channel: "web", details: "Successful web login" },
  { customerId: "CUST002", eventType: "login", eventTime: ISODate("2026-12-19T15:05:00Z"), channel: "mobile", details: "Successful mobile login" },
  { customerId: "CUST004", eventType: "login", eventTime: ISODate("2026-12-20T06:50:00Z"), channel: "web", details: "Successful web login" },
  { customerId: "CUST001", eventType: "login", eventTime: ISODate("2026-12-20T07:35:00Z"), channel: "mobile", details: "Successful mobile login" },
  { customerId: "CUST005", eventType: "login", eventTime: ISODate("2026-12-20T08:00:00Z"), channel: "mobile", details: "Successful mobile login" },
  { customerId: "CUST001", eventType: "login", eventTime: ISODate("2026-12-20T09:15:00Z"), channel: "web", details: "Successful web login" },
  { customerId: "CUST003", eventType: "transfer", eventTime: ISODate("2026-12-20T10:00:00Z"), channel: "web", details: "Transfer initiated" },
  { customerId: "CUST001", eventType: "login", eventTime: ISODate("2026-12-20T11:45:00Z"), channel: "mobile", details: "Successful mobile login" },
  { customerId: "CUST002", eventType: "login", eventTime: ISODate("2026-12-20T12:30:00Z"), channel: "web", details: "Successful web login" }
];

db.CustomerActivityLogs.insertMany(logs);

// Show the last five login events for one customer.
// Capped collections preserve insertion order; $natural:-1 reads newest first.
db.CustomerActivityLogs.find(
  { customerId: "CUST001", eventType: "login" }
).sort({ $natural: -1 }).limit(5);

// Optional: inspect all activity records for the selected customer.
db.CustomerActivityLogs.find({ customerId: "CUST001" }).sort({ eventTime: -1 });
