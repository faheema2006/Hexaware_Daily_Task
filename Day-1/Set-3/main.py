import csv
import time
patients = []
with open("patients.csv", newline="") as f:
    reader = csv.DictReader(f)
    for row in reader:
        row["patientId"] = int(row["patientId"])
        patients.append(row)
def linear_search(arr, target):
    for p in arr:
        if p["patientId"] == target:
            return p
    return None
def binary_search(arr, target):
    low = 0
    high = len(arr) - 1
    while low <= high:
        mid = (low + high) // 2
        if arr[mid]["patientId"] == target:
            return arr[mid]
        elif arr[mid]["patientId"] < target:
            low = mid + 1
        else:
            high = mid - 1
    return None
targets = [i * 20 for i in range(1, 1001)]
start = time.perf_counter()
for target in targets:
    linear_search(patients, target)
linear_time = time.perf_counter() - start
start = time.perf_counter()
for target in targets:
    binary_search(patients, target)
binary_time = time.perf_counter() - start
print("TOTAL PATIENTS:", len(patients))
print("\nTASK 1: PATIENT SEARCH")
print("Number of lookups:", len(targets))
print("Linear search time:", round(linear_time, 6), "seconds")
print("Binary search time:", round(binary_time, 6), "seconds")
print("Binary search is faster:", binary_time < linear_time)
import random
appointments = []
for i in range(1, 101):
    appointments.append({
        "patientId": i,
        "urgency": random.randint(1, 5),
        "arrivalTime": random.randint(0, 480)
    })
def selection_sort(arr):
    arr = arr.copy()
    swaps = 0
    for i in range(len(arr)):
        best = i
        for j in range(i + 1, len(arr)):
            if (arr[j]["urgency"], arr[j]["arrivalTime"]) < (arr[best]["urgency"], arr[best]["arrivalTime"]):
                best = j
        if best != i:
            arr[i], arr[best] = arr[best], arr[i]
            swaps += 1
    return arr, swaps
def quick_sort(arr):
    arr = arr.copy()
    swaps = [0]
    def sort(low, high):
        if low < high:
            pivot = arr[high]
            i = low - 1
            for j in range(low, high):
                if (arr[j]["urgency"], arr[j]["arrivalTime"]) <= (pivot["urgency"], pivot["arrivalTime"]):
                    i += 1
                    if i != j:
                        arr[i], arr[j] = arr[j], arr[i]
                        swaps[0] += 1
            if i + 1 != high:
                arr[i + 1], arr[high] = arr[high], arr[i + 1]
                swaps[0] += 1
            p = i + 1
            sort(low, p - 1)
            sort(p + 1, high)
    sort(0, len(arr) - 1)
    return arr, swaps[0]
start = time.perf_counter()
selection_result, selection_swaps = selection_sort(appointments)
selection_time = time.perf_counter() - start
start = time.perf_counter()
quick_result, quick_swaps = quick_sort(appointments)
quick_time = time.perf_counter() - start
print("\nTASK 2: SORTING")
print("Selection sort swaps:", selection_swaps)
print("Quick sort swaps:", quick_swaps)
print("Selection sort time:", round(selection_time, 6), "seconds")
print("Quick sort time:", round(quick_time, 6), "seconds")
print("Both sorted correctly:", selection_result == quick_result)
print("First five sorted appointments:", quick_result[:5])
bookings = set()
duplicates = []
def add_booking(patient_id, slot):
    key = (patient_id, slot)
    if key in bookings:
        duplicates.append(key)
        return False
    bookings.add(key)
    return True
for p in patients:
    add_booking(p["patientId"], p["slot"])
add_booking(99999, 10)
add_booking(99999, 10)
print("\nTASK 3: DOUBLE BOOKING DETECTION")
print("Unique patient-slot combinations:", len(bookings))
print("Duplicate test detected:", len(duplicates) > 0)
print("Duplicate examples:", duplicates[:5])
class MyQueue:
    def __init__(self):
        self.items = []
    def enqueue(self, value):
        self.items.append(value)
    def dequeue(self):
        if self.items:
            return self.items.pop(0)
        return None
class MyStack:
    def __init__(self):
        self.items = []
    def push(self, value):
        self.items.append(value)
    def pop(self):
        if self.items:
            return self.items.pop()
        return None
walk_in = MyQueue()
walk_in.enqueue("Patient 101")
walk_in.enqueue("Patient 102")
walk_in.enqueue("Patient 103")
history = MyStack()
history.push("Patient 201")
history.push("Patient 202")
history.push("Patient 203")
print("\nTASK 4: STACK AND QUEUE")
print("Next walk-in patient:", walk_in.dequeue())
print("Recently viewed patient:", history.pop())
appointments_dp = [
    (8, 11),
    (9, 10),
    (10, 12),
    (11, 13),
    (12, 14),
    (13, 15),
    (14, 16)
]
appointments_dp.sort(key=lambda x: x[1])
n = len(appointments_dp)
dp = [0] * n
for i in range(n):
    dp[i] = 1
    for j in range(i):
        if appointments_dp[j][1] <= appointments_dp[i][0]:
            dp[i] = max(dp[i], dp[j] + 1)
dp_result = max(dp)
greedy_count = 0
last_end = 0
for start, end in appointments_dp:
    if start >= last_end:
        greedy_count += 1
        last_end = end
print("\nTASK 5: DYNAMIC PROGRAMMING")
print("Maximum appointments using DP:", dp_result)
print("Appointments using Greedy:", greedy_count)
print("DP table:", dp)