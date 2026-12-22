
// Set 2: Insurance Policy Reporting
// Collection: claims_notes
// Assumed fields: status, claimDate, settlementDate, damageCategory
// Date fields should be stored as BSON Date values.

print("1. Claims per status");

db.claims_notes.aggregate([
  { $match: { status: { $type: "string" } } },
  {
    $group: {
      _id: "$status",
      claimCount: { $sum: 1 }
    }
  },
  { $sort: { claimCount: -1, _id: 1 } },
  {
    $project: {
      _id: 0,
      claimStatus: "$_id",
      claimCount: 1
    }
  }
]);

print("2. Average settlement time in days");

db.claims_notes.aggregate([
  {
    $match: {
      status: "Settled",
      claimDate: { $type: "date" },
      settlementDate: { $type: "date" }
    }
  },
  {
    $group: {
      _id: null,
      averageSettlementDays: {
        $avg: {
          $dateDiff: {
            startDate: "$claimDate",
            endDate: "$settlementDate",
            unit: "day"
          }
        }
      },
      settledClaimCount: { $sum: 1 }
    }
  },
  {
    $project: {
      _id: 0,
      averageSettlementDays: {
        $round: ["$averageSettlementDays", 2]
      },
      settledClaimCount: 1
    }
  }
]);

print("3. Top three damage categories");

db.claims_notes.aggregate([
  { $match: { damageCategory: { $type: "string" } } },
  {
    $group: {
      _id: "$damageCategory",
      claimCount: { $sum: 1 }
    }
  },
  { $sort: { claimCount: -1, _id: 1 } },
  { $limit: 3 },
  {
    $project: {
      _id: 0,
      damageCategory: "$_id",
      claimCount: 1
    }
  }
]);
