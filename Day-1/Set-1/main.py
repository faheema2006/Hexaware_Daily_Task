import csv
import os
import random
import time
from collections import deque

FILE = "orders.csv"

if not os.path.exists(FILE):
    with open(FILE, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["orderId", "customerId", "amount", "createdAt"])
        for i in range(1, 50001):
            w.writerow([i, random.randint(1, 10000), random.choice([100, 200, 300, 500, 750]), f"2026-12-{(i % 28) + 1:02d} {i % 24:02d}:{i % 60:02d}:00"])

orders = []
with open(FILE, newline="") as f:
    for row in csv.DictReader(f):
        row["orderId"] = int(row["orderId"])
        row["customerId"] = int(row["customerId"])
        row["amount"] = float(row["amount"])
        orders.append(row)

print("TOTAL ORDERS:", len(orders))

target = orders[-1]["orderId"]

start = time.perf_counter()
linear_result = next((o for o in orders if o["orderId"] == target), None)
linear_time = time.perf_counter() - start

sorted_orders = sorted(orders, key=lambda o: o["orderId"])
ids = [o["orderId"] for o in sorted_orders]
start = time.perf_counter()
low, high, binary_result = 0, len(ids) - 1, None
while low <= high:
    mid = (low + high) // 2
    if ids[mid] == target:
        binary_result = sorted_orders[mid]
        break
    if ids[mid] < target:
        low = mid + 1
    else:
        high = mid - 1
binary_time = time.perf_counter() - start

print("\nTASK 1: SEARCH")
print("Linear search:", linear_result["orderId"], f"{linear_time:.8f} seconds")
print("Binary search:", binary_result["orderId"], f"{binary_time:.8f} seconds")
print("Note: binary search requires sorted data; linear search does not.")

def bubble_desc(values):
    a = values[:]
    n = len(a)
    for i in range(n):
        for j in range(0, n - i - 1):
            if a[j] < a[j + 1]:
                a[j], a[j + 1] = a[j + 1], a[j]
    return a

def merge_desc(values):
    if len(values) <= 1:
        return values[:]
    mid = len(values) // 2
    left = merge_desc(values[:mid])
    right = merge_desc(values[mid:])
    result = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i] >= right[j]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    return result + left[i:] + right[j:]

sample = [500, 200, 800, 100, 400]
trace = sample[:]
print("\nTASK 2: SORTING TRACES")
for p in range(3):
    for j in range(len(trace) - p - 1):
        if trace[j] < trace[j + 1]:
            trace[j], trace[j + 1] = trace[j + 1], trace[j]
    print("Bubble pass", p + 1, ":", trace)

trace = sample[:]
width = 1

for p in range(3):
    merged = []
    for k in range(0, len(trace), 2 * width):
        merged.extend(merge_desc(trace[k:k + 2 * width]))
    trace = merged
    print("Merge pass", p + 1, ":", trace)
    width *= 2

amounts = [o["amount"] for o in orders[:10000]]
start = time.perf_counter()
bubble_result = bubble_desc(amounts)
bubble_time = time.perf_counter() - start
start = time.perf_counter()
merge_result = merge_desc(amounts)
merge_time = time.perf_counter() - start
start = time.perf_counter()
builtin_result = sorted(amounts, reverse=True)
builtin_time = time.perf_counter() - start

print("\n10,000-RECORD SORT BENCHMARK")
print(f"Bubble sort: {bubble_time:.6f} seconds")
print(f"Merge sort: {merge_time:.6f} seconds")
print(f"Built-in sort: {builtin_time:.6f} seconds")
print("All sorting results match:", bubble_result == merge_result == builtin_result)

seen = {}
duplicates = []

for o in orders:
    key = (o["customerId"], o["amount"], o["createdAt"][:16])
    if key in seen:
        duplicates.append((seen[key], o["orderId"]))
    else:
        seen[key] = o["orderId"]

print("\nTASK 3: DUPLICATE DETECTION")
print("Duplicate pairs found:", len(duplicates))
print("First duplicate pairs:", duplicates[:5])

class MyStack:
    def __init__(self):
        self.items = []
    def push(self, value):
        self.items.append(value)
    def pop(self):
        return self.items.pop() if self.items else None

class MyQueue:
    def __init__(self):
        self.items = []
    def enqueue(self, value):
        self.items.append(value)
    def dequeue(self):
        return self.items.pop(0) if self.items else None

print("\nTASK 4: STACK AND QUEUE")
undo = MyStack()
undo.push("Edit order 101 amount to 500")
undo.push("Edit order 102 amount to 750")
print("Custom stack undo:", undo.pop())

dispatch = MyQueue()
dispatch.enqueue(101)
dispatch.enqueue(102)
dispatch.enqueue(103)
print("Custom queue dispatch:", dispatch.dequeue())

builtin_stack = []
builtin_stack.append("Edit order 101")
builtin_stack.append("Edit order 102")
print("Built-in list stack undo:", builtin_stack.pop())

builtin_queue = deque([101, 102, 103])
print("Built-in deque dispatch:", builtin_queue.popleft())

denominations = [500, 200, 100, 50, 20, 10, 5, 2, 1]
refund = 786
remaining = refund
greedy_coins = []
for coin in denominations:
    while remaining >= coin:
        greedy_coins.append(coin)
        remaining -= coin

coins = [1, 3, 4]
amount = 6
dp = [0] + [float("inf")] * amount
choice = [0] * (amount + 1)
for x in range(1, amount + 1):
    for coin in coins:
        if coin <= x and dp[x - coin] + 1 < dp[x]:
            dp[x] = dp[x - coin] + 1
            choice[x] = coin

solution = []
x = amount
while x > 0:
    solution.append(choice[x])
    x -= choice[x]

print("\nTASK 5: REFUND")
print("Greedy denominations for", refund, ":", greedy_coins)
print("Greedy number of notes/coins:", len(greedy_coins))
print("Greedy fails example: denominations [1, 3, 4], amount 6")
print("Greedy gives 4 + 1 + 1 = 3 coins")
print("Dynamic programming gives:", solution, "=", len(solution), "coins")
print("\nPROGRAM COMPLETED")