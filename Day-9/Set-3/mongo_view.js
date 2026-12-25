db.createView(
    "subscriber_unread_notifications",
    "notification_log",
    [
        {
            $group: {
                _id: "$subscriberId",
                unreadCount: {
                    $sum: {
                        $cond: [
                            { $eq: ["$isRead", false] },
                            1,
                            0
                        ]
                    }
                }
            }
        },
        {
            $project: {
                _id: 0,
                subscriberId: "$_id",
                unreadCount: 1
            }
        },
        {
            $match: {
                unreadCount: { $gt: 0 }
            }
        },
        {
            $sort: {
                unreadCount: -1
            }
        }
    ]
);
db.subscriber_unread_notifications.find();
db.subscriber_unread_notifications.find({
    subscriberId: 101
});