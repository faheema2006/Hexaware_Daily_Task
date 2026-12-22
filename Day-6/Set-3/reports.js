print("1. Hourly usage");

db.usage_events.aggregate([
  {
    $match: {
      eventTime: { $type: "date" }
    }
  },
  {
    $group: {
      _id: {
        $dateToString: {
          format: "%Y-%m-%d %H:00",
          date: "$eventTime"
        }
      },
      totalUsageMB: {
        $sum: { $ifNull: ["$dataUsedMB", 0] }
      },
      eventCount: { $sum: 1 }
    }
  },
  { $sort: { _id: 1 } },
  {
    $project: {
      _id: 0,
      hour: "$_id",
      totalUsageMB: 1,
      eventCount: 1
    }
  }
]);

print("2. Average session length");

db.usage_events.aggregate([
  {
    $match: {
      sessionDurationMinutes: { $type: "number" }
    }
  },
  {
    $group: {
      _id: null,
      averageSessionMinutes: {
        $avg: "$sessionDurationMinutes"
      },
      totalSessions: { $sum: 1 }
    }
  },
  {
    $project: {
      _id: 0,
      averageSessionMinutes: {
        $round: ["$averageSessionMinutes", 2]
      },
      totalSessions: 1
    }
  }
]);

print("3. Busiest cell tower");

db.usage_events.aggregate([
  {
    $match: {
      cellTower: { $type: "string" }
    }
  },
  {
    $group: {
      _id: "$cellTower",
      totalEvents: { $sum: 1 },
      totalUsageMB: {
        $sum: { $ifNull: ["$dataUsedMB", 0] }
      }
    }
  },
  { $sort: { totalEvents: -1, _id: 1 } },
  { $limit: 1 },
  {
    $project: {
      _id: 0,
      cellTower: "$_id",
      totalEvents: 1,
      totalUsageMB: 1
    }
  }
]);
