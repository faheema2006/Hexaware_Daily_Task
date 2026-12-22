class Node:
    def __init__(self, value):
        self.value = value
        self.left = None
        self.right = None
def insert(root, value):
    if root is None:
        return Node(value)
    if value < root.value:
        root.left = insert(root.left, value)
    elif value > root.value:
        root.right = insert(root.right, value)
    return root
def search(root, target):
    if root is None or root.value == target:
        return root is not None
    if target < root.value:
        return search(root.left, target)
    return search(root.right, target)
def height(root):
    if root is None:
        return 0
    return 1 + max(height(root.left), height(root.right))
hub_codes = ["H50", "H30", "H70", "H20", "H40", "H60", "H80"]
root = None
for hub in hub_codes:
    root = insert(root, hub)
print("TASK 1: HUB BINARY SEARCH TREE")
print("Inserted hubs:", hub_codes)
print("Search H40:", search(root, "H40"))
print("Search H90:", search(root, "H90"))
print("Tree height:", height(root))
sorted_root = None
for hub in sorted(hub_codes):
    sorted_root = insert(sorted_root, hub)
print("Height with sorted input:", height(sorted_root))
tracking = {
    "PKG101": "HUB01",
    "PKG102": "HUB02",
    "PKG103": "HUB01",
    "PKG104": "HUB03"
}
scans = set()
duplicate_scans = []
scan_records = [
    ("PKG101", "HUB01"),
    ("PKG102", "HUB02"),
    ("PKG101", "HUB01"),
    ("PKG103", "HUB01"),
    ("PKG104", "HUB03"),
    ("PKG102", "HUB02")
]
for tracking_number, hub in scan_records:
    key = (tracking_number, hub)
    if key in scans:
        duplicate_scans.append(key)
    else:
        scans.add(key)
print("\nTASK 2: PARCEL TRACKING")
print("Total parcels:", len(tracking))
print("Duplicate scans:", duplicate_scans)
print("Parcel PKG101 hub:", tracking.get("PKG101"))
print("Unknown parcel:", tracking.get("PKG999"))
graph = {
    "HUB01": ["HUB02", "HUB03"],
    "HUB02": ["HUB04", "HUB05"],
    "HUB03": ["HUB06"],
    "HUB04": ["HUB07"],
    "HUB05": ["HUB07"],
    "HUB06": ["HUB08"],
    "HUB07": ["HUB09"],
    "HUB08": ["HUB10"],
    "HUB09": ["HUB10"],
    "HUB10": []
}
def bfs(graph, start, target):
    if start not in graph or target not in graph:
        return []
    queue = [start]
    parent = {start: None}
    index = 0
    while index < len(queue):
        current = queue[index]
        index += 1
        if current == target:
            path = []
            while current is not None:
                path.append(current)
                current = parent[current]
            return path[::-1]
        for neighbour in graph[current]:
            if neighbour not in parent:
                parent[neighbour] = current
                queue.append(neighbour)
    return []
def dfs(graph, start):
    visited = set()
    order = []
    def visit(node):
        visited.add(node)
        order.append(node)
        for neighbour in graph[node]:
            if neighbour not in visited:
                visit(neighbour)
    if start in graph:
        visit(start)
    return order
print("\nTASK 3: LOGISTICS NETWORK")
print("Number of hubs:", len(graph))
print("Shortest route HUB01 to HUB10:", bfs(graph, "HUB01", "HUB10"))
print("Hubs reachable from central depot:", dfs(graph, "HUB01"))
hourly_parcels = [
    120, 150, 180, 200, 250, 300,
    350, 400, 380, 320, 280, 240,
    200, 180, 160, 140, 130, 150,
    170, 190, 210, 230, 250, 270
]
window_size = 4
window_sum = sum(hourly_parcels[:window_size])
maximum_sum = window_sum
best_start = 0
for i in range(window_size, len(hourly_parcels)):
    window_sum += hourly_parcels[i] - hourly_parcels[i - window_size]
    if window_sum > maximum_sum:
        maximum_sum = window_sum
        best_start = i - window_size + 1
average = maximum_sum / window_size
print("\nTASK 4: DELIVERY WINDOW ANALYSIS")
print("Hourly parcel counts:", hourly_parcels)
print("Best 4-hour window:", best_start, "to", best_start + 3)
print("Maximum parcel count:", maximum_sum)
print("Highest average:", average)
route = "HUB01-HUB02-HUB03-HUB02-HUB01"
normalized = ""
for character in route:
    if character.isalnum():
        normalized += character.upper()
left = 0
right = len(normalized) - 1
is_palindrome = True
while left < right:
    if normalized[left] != normalized[right]:
        is_palindrome = False
        break
    left += 1
    right -= 1
print("\nTASK 5: PALINDROME ROUTE")
print("Original route:", route)
print("Normalized route:", normalized)
print("Is palindrome:", is_palindrome)
empty_route = ""
print("Empty route palindrome:", empty_route == empty_route[::-1])