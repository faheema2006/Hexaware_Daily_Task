import random
import time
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
def inorder(root):
    if root:
        inorder(root.left)
        print(root.value, end=" ")
        inorder(root.right)
def preorder(root):
    if root:
        print(root.value, end=" ")
        preorder(root.left)
        preorder(root.right)
def postorder(root):
    if root:
        postorder(root.left)
        postorder(root.right)
        print(root.value, end=" ")
def search(root, target):
    if root is None or root.value == target:
        return root
    if target < root.value:
        return search(root.left, target)
    return search(root.right, target)
categories = [
    "Electronics", "Fashion", "Books", "Home", "Beauty",
    "Sports", "Toys", "Furniture", "Grocery", "Mobiles",
    "Laptops", "Footwear", "Jewellery", "Kitchen", "Stationery"
]
root = None
for category in categories:
    root = insert(root, category)
print("TASK 1: BINARY SEARCH TREE")
print("Inorder traversal:")
inorder(root)
print("\nPreorder traversal:")
preorder(root)
print("\nPostorder traversal:")
postorder(root)
print("\nCategory found:", search(root, "Mobiles") is not None)
print("Missing category found:", search(root, "Automotive") is not None)
class HashTable:
    def __init__(self, capacity):
        self.capacity = capacity
        self.buckets = [[] for i in range(capacity)]
    def get_index(self, sku):
        return int(sku[3:]) % self.capacity
    def insert(self, sku, product):
        index = self.get_index(sku)
        self.buckets[index].append((sku, product))
    def search(self, sku):
        index = self.get_index(sku)
        for key, value in self.buckets[index]:
            if key == sku:
                return value
        return None
small_table = HashTable(5)
small_table.insert("SKU00001", "Laptop")
small_table.insert("SKU00006", "Mobile")
print("\nTASK 2: HASH TABLE")
print("Collision bucket:", small_table.get_index("SKU00001"))
print("Second SKU bucket:", small_table.get_index("SKU00006"))
print("Collision demonstrated:", small_table.get_index("SKU00001") == small_table.get_index("SKU00006"))
print("Collision search result:", small_table.search("SKU00006"))
large_table = HashTable(1009)
sku_map = {}
for i in range(1, 100001):
    sku = "SKU" + str(i).zfill(5)
    product = "Product" + str(i)
    large_table.insert(sku, product)
    sku_map[sku] = product
targets = ["SKU" + str(i).zfill(5) for i in range(1, 100001)]
start = time.perf_counter()
for sku in targets:
    large_table.search(sku)
custom_time = time.perf_counter() - start
start = time.perf_counter()
for sku in targets:
    sku_map.get(sku)
builtin_time = time.perf_counter() - start
print("Total SKUs:", len(targets))
print("Custom hash table lookup time:", round(custom_time, 6), "seconds")
print("Built-in dictionary lookup time:", round(builtin_time, 6), "seconds")
print("Built-in dictionary is faster:", builtin_time < custom_time)
graph = {
    "inventory": ["pricing", "search"],
    "pricing": ["cart", "checkout"],
    "search": ["storefront"],
    "cart": ["checkout"],
    "storefront": [],
    "checkout": []
}
def bfs_topological(graph):
    indegree = {node: 0 for node in graph}
    for node in graph:
        for neighbour in graph[node]:
            indegree[neighbour] += 1
    queue = [node for node in graph if indegree[node] == 0]
    order = []
    index = 0
    while index < len(queue):
        node = queue[index]
        index += 1
        order.append(node)
        for neighbour in graph[node]:
            indegree[neighbour] -= 1
            if indegree[neighbour] == 0:
                queue.append(neighbour)
    return order, len(order) == len(graph)
def dfs_topological(graph):
    state = {node: 0 for node in graph}
    order = []
    cycle = False
    def visit(node):
        nonlocal cycle
        state[node] = 1
        for neighbour in graph[node]:
            if state[neighbour] == 1:
                cycle = True
            elif state[neighbour] == 0:
                visit(neighbour)
        state[node] = 2
        order.append(node)
    for node in graph:
        if state[node] == 0:
            visit(node)
    if cycle:
        return [], False
    return order[::-1], True
bfs_order, bfs_valid = bfs_topological(graph)
dfs_order, dfs_valid = dfs_topological(graph)
cycle_graph = {node: neighbours.copy() for node, neighbours in graph.items()}
cycle_graph["cart"].append("inventory")
cycle_order, cycle_valid = bfs_topological(cycle_graph)
print("\nTASK 3: MICROSERVICE DEPENDENCIES")
print("BFS deployment order:", bfs_order)
print("BFS valid:", bfs_valid)
print("DFS deployment order:", dfs_order)
print("DFS valid:", dfs_valid)
print("Circular dependency detected:", not cycle_valid)
random.seed(42)
traffic = []
for minute in range(1440):
    hour = minute // 60
    requests = random.randint(80, 150)
    if 12 <= hour < 15:
        requests += 120
    traffic.append(requests)
window_size = 180
window_sum = sum(traffic[:window_size])
maximum_sum = window_sum
best_start = 0
for i in range(window_size, len(traffic)):
    window_sum += traffic[i] - traffic[i - window_size]
    if window_sum > maximum_sum:
        maximum_sum = window_sum
        best_start = i - window_size + 1
start_hour = best_start // 60
start_minute = best_start % 60
end_minute = best_start + window_size
end_hour = end_minute // 60
end_minute = end_minute % 60
print("\nTASK 4: SLIDING WINDOW")
print("Busiest 3-hour window:", f"{start_hour:02d}:{start_minute:02d} to {end_hour:02d}:{end_minute:02d}")
print("Total requests in busiest window:", maximum_sum)
order_values = [10, 20, 30, 40, 50, 50, 60, 70, 80, 90, 100]
gift_card_value = 100
left = 0
right = len(order_values) - 1
pairs = []
while left < right:
    total = order_values[left] + order_values[right]
    if total == gift_card_value:
        pairs.append((order_values[left], order_values[right]))
        left_value = order_values[left]
        right_value = order_values[right]
        while left < right and order_values[left] == left_value:
            left += 1
        while left < right and order_values[right] == right_value:
            right -= 1
    elif total < gift_card_value:
        left += 1
    else:
        right -= 1
print("\nTASK 5: TWO POINTERS")
print("Sorted order values:", order_values)
print("Gift-card value:", gift_card_value)
print("Matching pairs:", pairs)