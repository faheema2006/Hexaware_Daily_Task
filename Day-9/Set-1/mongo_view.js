db.createView(
    "order_status_summary",
    "orders",
    [
        {
            $group: {
                _id: "$orderStatus",
                totalOrders: {
                    $sum: 1
                },
                totalOrderValue: {
                    $sum: "$orderTotal"
                },
                averageOrderValue: {
                    $avg: "$orderTotal"
                }
            }
        },
        {
            $project: {
                _id: 0,
                orderStatus: "$_id",
                totalOrders: 1,
                totalOrderValue: 1,
                averageOrderValue: {
                    $round: ["$averageOrderValue", 2]
                }
            }
        },
        {
            $sort: {
                totalOrders: -1
            }
        }
    ]
);
db.order_status_summary.find();
db.order_status_summary.find({
    orderStatus: "Pending"
});