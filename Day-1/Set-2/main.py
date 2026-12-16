
import csv
import time
from datetime import datetime

transactions = []

with open("transactions.csv", newline="") as f:
    for row in csv.DictReader(f):
        row["transactionId"] = int(row["transactionId"])
        row["account"] = int(row["account"])
        row["amount"] = float(row["amount"])
        row["postingDate"] = datetime.strptime(row["postingDate"], "%Y-%m-%d %H:%M:%S")
        transactions.append(row)

print("TOTAL TRANSACTIONS:", len(transactions))

# TASK 1: BINARY SEARCH VS LINEAR SEARCH

ids = [t["transactionId"] for t in transactions]

def binary_search(arr, target):
    low, high = 0, len(arr) - 1
    comparisons = 0
    while low <= high:
        mid = (low + high) // 2
        comparisons += 1
        if arr[mid] == target:
            return comparisons
        elif arr[mid] < target:
            low = mid + 1
        else:
            high = mid - 1
    return comparisons

binary_counts = [binary_search(ids, x) for x in ids]

print("\nTASK 1: SEARCH")
print("Binary best comparisons:", min(binary_counts))
print("Binary average comparisons:", round(sum(binary_counts) / len(binary_counts), 2))
print("Binary worst comparisons:", max(binary_counts))
print("Linear best comparisons:", 1)
print("Linear average comparisons:", (len(ids) + 1) / 2)
print("Linear worst comparisons:", len(ids))

# TASK 2: INSERTION SORT VS MERGE SORT

def insertion_sort(data):
    a = data[:]
    for i in range(1, len(a)):
        key = a[i]
        j = i - 1
        while j >= 0 and a[j]["postingDate"] > key["postingDate"]:
            a[j + 1] = a[j]
            j -= 1
        a[j + 1] = key
    return a

def merge_sort(data):
    if len(data) <= 1:
        return data[:]
    mid = len(data) // 2
    left = merge_sort(data[:mid])
    right = merge_sort(data[mid:])
    result = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i]["postingDate"] <= right[j]["postingDate"]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    return result + left[i:] + right[j:]

statement = [t for t in transactions if t["account"] == transactions[0]["account"]]

start_time = time.perf_counter()
insertion_result = insertion_sort(statement)
insertion_time = time.perf_counter() - start_time

start_time = time.perf_counter()
merge_result = merge_sort(statement)
merge_time = time.perf_counter() - start_time

print("\nTASK 2: SORTING")
print("Customer statement records:", len(statement))
print("Insertion sort time:", round(insertion_time, 6), "seconds")
print("Merge sort time:", round(merge_time, 6), "seconds")
print("Both sorted by date:", insertion_result == merge_result)
print("Stable sorting: equal timestamps retain their original order.")

# TASK 3: DUPLICATE POSTING DETECTION

groups = {}
duplicates = []

for t in transactions:
    key = (t["account"], t["amount"], t["merchant"])
    if key not in groups:
        groups[key] = []
    groups[key].append(t)

for group in groups.values():
    group.sort(key=lambda t: t["postingDate"])
    left = 0

    for i in range(len(group)):
        while (group[i]["postingDate"] - group[left]["postingDate"]).total_seconds() > 60:
            left += 1

        for j in range(left, i):
            duplicates.append((group[j]["transactionId"], group[i]["transactionId"]))

print("\nTASK 3: DUPLICATES")
print("Duplicate postings found:", len(duplicates))
print("First duplicate pairs:", duplicates[:5])

# TASK 4: CUSTOM STACK AND QUEUE

class MyStack:
    def __init__(self):
        self.items = []
    def push(self, value):
        self.items.append(value)
    def pop(self):
        if self.items:
            return self.items.pop()
        return None

class MyQueue:
    def __init__(self):
        self.items = []
    def enqueue(self, value):
        self.items.append(value)
    def dequeue(self):
        if self.items:
            return self.items.pop(0)
        return None

adjustments = MyStack()
adjustments.push("Adjustment 101")
adjustments.push("Adjustment 102")

review = MyQueue()
review.enqueue(201)
review.enqueue(202)
review.enqueue(203)

print("\nTASK 4: STACK AND QUEUE")
print("Reverse last adjustment:", adjustments.pop())
print("Next manual review:", review.dequeue())

# TASK 5: DIVIDE AND CONQUER VS BRUTE FORCE

amounts = [t["amount"] for t in transactions]

def divide_min_max(arr, low, high):
    if low == high:
        return arr[low], arr[low]
    if high == low + 1:
        return min(arr[low], arr[high]), max(arr[low], arr[high])
    mid = (low + high) // 2
    min1, max1 = divide_min_max(arr, low, mid)
    min2, max2 = divide_min_max(arr, mid + 1, high)
    return min(min1, min2), max(max1, max2)

start_time = time.perf_counter()
divide_result = divide_min_max(amounts, 0, len(amounts) - 1)
divide_time = time.perf_counter() - start_time

start_time = time.perf_counter()
brute_min = min(amounts)
brute_max = max(amounts)
brute_time = time.perf_counter() - start_time

print("\nTASK 5: MINIMUM AND MAXIMUM")
print("Divide and conquer minimum:", divide_result[0])
print("Divide and conquer maximum:", divide_result[1])
print("Brute force minimum:", brute_min)
print("Brute force maximum:", brute_max)
print("Divide and conquer time:", round(divide_time, 6), "seconds")
print("Brute force time:", round(brute_time, 6), "seconds")

print("\nALL FIVE TASKS COMPLETED")
