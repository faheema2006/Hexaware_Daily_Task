import csv
import random
from datetime import datetime, timedelta
random.seed(42)
start = datetime(2026, 12, 16)
with open("transactions.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["transactionId", "account", "amount", "merchant", "postingDate"])
    for i in range(1, 100001):
        date = start + timedelta(
            minutes=random.randint(0, 1439),
            seconds=random.randint(0, 59)
        )
        w.writerow([
            i,
            random.randint(1000, 9999),
            random.choice([100, 200, 300, 500, 750, 1000]),
            random.choice(["Amazon", "Walmart", "Target", "Flipkart", "Reliance"]),
            date.strftime("%Y-%m-%d %H:%M:%S")
        ])
print("100,000 transactions generated successfully!")