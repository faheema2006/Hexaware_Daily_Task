import csv
import random
from datetime import datetime, timedelta

random.seed(42)
start = datetime(2026, 12, 1)

with open("orders.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["orderId", "customerId", "amount", "createdAt"])
    for i in range(1, 50001):
        date = start + timedelta(
            minutes=random.randint(0, 43199),
            seconds=random.randint(0, 59)
        )
        w.writerow([
            i,
            random.randint(1000, 9999),
            random.choice([100, 200, 300, 500, 750, 1000]),
            date.strftime("%Y-%m-%d %H:%M:%S")
        ])

print("50,000 orders generated successfully!")