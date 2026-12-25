db.createView(
    "unresolved_complaints",
    "customer_communications",
    [
        {
            $match: {
                communicationType: "Complaint",
                resolutionStatus: "Unresolved"
            }
        },
        {
            $project: {
                _id: 0,
                communicationId: 1,
                customerId: 1,
                subject: 1,
                message: 1,
                communicationDate: 1,
                resolutionStatus: 1
            }
        },
        {
            $sort: {
                communicationDate: -1
            }
        }
    ]
);
db.unresolved_complaints.find();
db.unresolved_complaints.find({
    customerId: 101
});