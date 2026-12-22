// Set 1 - Retail Sales Reporting
// MongoDB aggregation pipelines (mongosh / MongoDB Compass).
//
// Assumed document model:
// orders: {
//   _id, customerId, orderDate, orderTotal,
//   city, items: [{ productId, productName, category, quantity, unitPrice }]
// }
// Each order embeds its items and the customer's city.
// Revenue = quantity * unitPrice.

print("1. Month-wise sales");
db.orders.aggregate([
  { $unwind: "$items" },
  {
    $group: {
      _id: {
        year: { $year: "$orderDate" },
        month: { $month: "$orderDate" }
      },
      monthlySales: {
        $sum: { $multiply: ["$items.quantity", "$items.unitPrice"] }
      }
    }
  },
  {
    $project: {
      _id: 0,
      year: "$_id.year",
      month: "$_id.month",
      monthlySales: { $round: ["$monthlySales", 2] }
    }
  },
  { $sort: { year: 1, month: 1 } }
]);

print("2. Top products by revenue");
db.orders.aggregate([
  { $unwind: "$items" },
  {
    $group: {
      _id: "$items.productId",
      productName: { $first: "$items.productName" },
      totalRevenue: {
        $sum: { $multiply: ["$items.quantity", "$items.unitPrice"] }
      }
    }
  },
  { $sort: { totalRevenue: -1 } },
  { $limit: 5 },
  {
    $project: {
      _id: 0,
      productId: "$_id",
      productName: 1,
      totalRevenue: { $round: ["$totalRevenue", 2] }
    }
  }
]);

print("3. Average basket value by city");
db.orders.aggregate([
  {
    $match: {
      orderTotal: { $type: "number" },
      city: { $type: "string" }
    }
  },
  {
    $group: {
      _id: "$city",
      averageBasketValue: { $avg: "$orderTotal" },
      orderCount: { $sum: 1 }
    }
  },
  {
    $project: {
      _id: 0,
      city: "$_id",
      averageBasketValue: { $round: ["$averageBasketValue", 2] },
      orderCount: 1
    }
  },
  { $sort: { averageBasketValue: -1 } }
]);
