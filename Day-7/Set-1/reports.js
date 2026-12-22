db.shipments.aggregate([
    {
        $lookup: {
            from: "delivery_events",
            localField: "shipmentId",
            foreignField: "shipmentId",
            as: "deliveryEvents"
        }
    },
    {
        $unwind: "$deliveryEvents"
    },
    {
        $project: {
            _id: 0,
            shipmentId: 1,
            customerId: 1,
            carrierId: 1,
            shipmentStatus: "$status",
            eventStatus: "$deliveryEvents.eventStatus",
            eventTime: "$deliveryEvents.eventTime",
            eventNotes: "$deliveryEvents.eventNotes"
        }
    },
    {
        $sort: { shipmentId: 1, eventTime: 1 }
    }
]);
db.customers.aggregate([
    {
        $lookup: {
            from: "shipments",
            localField: "customerId",
            foreignField: "customerId",
            as: "shipments"
        }
    },
    {
        $project: {
            _id: 0,
            customerId: 1,
            customerName: 1,
            shipmentCount: { $size: "$shipments" },
            shipments: {
                $map: {
                    input: "$shipments",
                    as: "shipment",
                    in: {
                        shipmentId: "$$shipment.shipmentId",
                        status: "$$shipment.status",
                        shippingCost: "$$shipment.shippingCost",
                        originHubId: "$$shipment.originHubId",
                        destinationHubId: "$$shipment.destinationHubId"
                    }
                }
            }
        }
    }
]);
db.carriers.aggregate([
    {
        $lookup: {
            from: "shipments",
            let: { carrierKey: "$carrierId" },
            pipeline: [
                {
                    $match: {
                        $expr: {
                            $eq: ["$carrierId", "$$carrierKey"]
                        },
                        expectedDeliveryDate: { $type: "date" },
                        actualDeliveryDate: { $type: "date" }
                    }
                },
                {
                    $project: {
                        delayDays: {
                            $dateDiff: {
                                startDate: "$expectedDeliveryDate",
                                endDate: "$actualDeliveryDate",
                                unit: "day"
                            }
                        }
                    }
                }
            ],
            as: "deliveredShipments"
        }
    },
    {
        $project: {
            _id: 0,
            carrierId: 1,
            carrierName: 1,
            shipmentCount: { $size: "$deliveredShipments" },
            averageDelayDays: {
                $cond: [
                    { $gt: [{ $size: "$deliveredShipments" }, 0] },
                    { $round: [{ $avg: "$deliveredShipments.delayDays" }, 2] },
                    null
                ]
            }
        }
    },
    {
        $sort: { averageDelayDays: -1 }
    }
]);