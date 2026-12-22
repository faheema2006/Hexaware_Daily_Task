db.returns_feedback.aggregate([
    {
        $lookup: {
            from: "sale_items",
            localField: "saleItemId",
            foreignField: "saleItemId",
            as: "itemDetails"
        }
    },
    {
        $unwind: "$itemDetails"
    },
    {
        $lookup: {
            from: "products",
            localField: "itemDetails.productId",
            foreignField: "productId",
            as: "productDetails"
        }
    },
    {
        $unwind: "$productDetails"
    },
    {
        $project: {
            _id: 0,
            returnId: 1,
            returnDate: 1,
            returnQuantity: 1,
            returnReason: 1,
            feedback: 1,
            productName: "$productDetails.productName",
            category: "$productDetails.category"
        }
    }
]);
db.returns_feedback.aggregate([
    {
        $lookup: {
            from: "sale_items",
            localField: "saleItemId",
            foreignField: "saleItemId",
            as: "itemDetails"
        }
    },
    {
        $unwind: "$itemDetails"
    },
    {
        $lookup: {
            from: "sales",
            localField: "itemDetails.saleId",
            foreignField: "saleId",
            as: "saleDetails"
        }
    },
    {
        $unwind: "$saleDetails"
    },
    {
        $lookup: {
            from: "customers",
            localField: "saleDetails.customerId",
            foreignField: "customerId",
            as: "customerDetails"
        }
    },
    {
        $unwind: "$customerDetails"
    },
    {
        $lookup: {
            from: "stores",
            localField: "saleDetails.storeId",
            foreignField: "storeId",
            as: "storeDetails"
        }
    },
    {
        $unwind: "$storeDetails"
    },
    {
        $project: {
            _id: 0,
            returnId: 1,
            returnDate: 1,
            returnReason: 1,
            feedback: 1,
            customerName: "$customerDetails.customerName",
            storeName: "$storeDetails.storeName",
            region: "$storeDetails.region"
        }
    }
]);
db.returns_feedback.aggregate([
    {
        $lookup: {
            from: "refunds",
            localField: "returnId",
            foreignField: "returnId",
            as: "refundDetails"
        }
    },
    {
        $unwind: {
            path: "$refundDetails",
            preserveNullAndEmptyArrays: true
        }
    },
    {
        $group: {
            _id: "$returnReason",
            totalReturns: {
                $sum: 1
            },
            totalRefundValue: {
                $sum: {
                    $cond: [
                        {
                            $eq: [
                                "$refundDetails.refundStatus",
                                "Completed"
                            ]
                        },
                        "$refundDetails.refundAmount",
                        0
                    ]
                }
            }
        }
    },
    {
        $project: {
            _id: 0,
            returnReason: "$_id",
            totalReturns: 1,
            totalRefundValue: 1
        }
    },
    {
        $sort: {
            totalRefundValue: -1
        }
    }
]);