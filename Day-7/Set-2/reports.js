db.loans.aggregate([
    {
        $lookup: {
            from: "customers",
            localField: "customerId",
            foreignField: "customerId",
            as: "customer"
        }
    },
    {
        $lookup: {
            from: "repayments",
            localField: "loanId",
            foreignField: "loanId",
            as: "repayments"
        }
    },
    {
        $unwind: {
            path: "$customer",
            preserveNullAndEmptyArrays: true
        }
    },
    {
        $project: {
            _id: 0,
            loanId: 1,
            loanAmount: 1,
            loanStatus: 1,
            customerName: "$customer.customerName",
            repayments: 1
        }
    }
]);
db.loans.aggregate([
    {
        $lookup: {
            from: "customers",
            localField: "customerId",
            foreignField: "customerId",
            as: "customer"
        }
    },
    {
        $unwind: "$customer"
    },
    {
        $group: {
            _id: "$customerId",
            customerName: { $first: "$customer.customerName" },
            totalLoans: { $sum: 1 },
            totalLoanExposure: { $sum: "$loanAmount" }
        }
    },
    {
        $project: {
            _id: 0,
            customerId: "$_id",
            customerName: 1,
            totalLoans: 1,
            totalLoanExposure: 1
        }
    },
    {
        $sort: { totalLoanExposure: -1 }
    }
]);
db.loans.aggregate([
    {
        $lookup: {
            from: "repayments",
            let: { currentLoanId: "$loanId" },
            pipeline: [
                {
                    $match: {
                        $expr: {
                            $eq: ["$loanId", "$$currentLoanId"]
                        }
                    }
                },
                {
                    $sort: { repaymentDate: -1 }
                },
                {
                    $limit: 1
                }
            ],
            as: "lastRepayment"
        }
    },
    {
        $unwind: {
            path: "$lastRepayment",
            preserveNullAndEmptyArrays: true
        }
    },
    {
        $project: {
            _id: 0,
            loanId: 1,
            customerId: 1,
            loanAmount: 1,
            lastRepaymentDate: "$lastRepayment.repaymentDate",
            lastRepaymentAmount: "$lastRepayment.amountPaid"
        }
    }
]);