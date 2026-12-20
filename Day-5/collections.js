use("retail_inventory");

db.createCollection("reviews", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["sku", "customerId", "rating", "reviewText", "createdAt"],
      properties: {
        sku: {
          bsonType: "string",
          description: "Product SKU is required"
        },
        customerId: {
          bsonType: "string",
          description: "Customer identifier is required"
        },
        rating: {
          bsonType: "int",
          minimum: 1,
          maximum: 5,
          description: "Rating must be an integer from 1 to 5"
        },
        reviewText: {
          bsonType: "string",
          minLength: 1,
          description: "Review text is required"
        },
        createdAt: {
          bsonType: "date",
          description: "Review date is required"
        },
        tags: {
          bsonType: "array",
          items: { bsonType: "string" }
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.reviews.insertMany([
  { sku: "SKU-001", customerId: "C001", rating: 5, reviewText: "Works smoothly and feels reliable.", createdAt: new Date("2026-01-02"), tags: ["electronics", "useful"] },
  { sku: "SKU-002", customerId: "C002", rating: 4, reviewText: "Bright light for a study desk.", createdAt: new Date("2026-01-03"), tags: ["lighting"] },
  { sku: "SKU-003", customerId: "C003", rating: 3, reviewText: "Comfortable, but assembly took time.", createdAt: new Date("2026-01-04"), tags: ["furniture"] },
  { sku: "SKU-004", customerId: "C004", rating: 5, reviewText: "Good paper quality.", createdAt: new Date("2026-01-05"), tags: ["stationery"] },
  { sku: "SKU-005", customerId: "C005", rating: 4, reviewText: "Good grip and stitching.", createdAt: new Date("2026-01-06"), tags: ["sports"] },
  { sku: "SKU-006", customerId: "C006", rating: 2, reviewText: "The size was smaller than expected.", createdAt: new Date("2026-01-07"), tags: ["clothing"] },
  { sku: "SKU-007", customerId: "C007", rating: 5, reviewText: "Clear examples for beginners.", createdAt: new Date("2026-01-08"), tags: ["books"] },
  { sku: "SKU-008", customerId: "C008", rating: 4, reviewText: "Fun set with sturdy pieces.", createdAt: new Date("2026-01-09"), tags: ["toys"] },
  { sku: "SKU-009", customerId: "C009", rating: 3, reviewText: "Useful set, but quite heavy.", createdAt: new Date("2026-01-10"), tags: ["kitchen"] },
  { sku: "SKU-010", customerId: "C010", rating: 5, reviewText: "Absorbs quickly and smells pleasant.", createdAt: new Date("2026-01-11"), tags: ["beauty"] }
]);

db.reviews.find({ sku: "SKU-001" });

db.reviews.updateOne(
  { sku: "SKU-002", customerId: "C002" },
  { $set: { rating: 5, reviewText: "Very bright and useful for studying." } }
);

db.reviews.deleteOne({ sku: "SKU-010", customerId: "C010" });
