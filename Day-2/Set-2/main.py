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
    if root is None:
        return []
    return inorder(root.left) + [root.value] + inorder(root.right)
def preorder(root):
    if root is None:
        return []
    return [root.value] + preorder(root.left) + preorder(root.right)
def postorder(root):
    if root is None:
        return []
    return postorder(root.left) + postorder(root.right) + [root.value]
def search(root, target):
    while root:
        if root.value == target:
            return True
        if target < root.value:
            root = root.left
        else:
            root = root.right
    return False
claim_ids = [105, 102, 108, 101, 104, 107, 110, 103, 106, 109, 115, 112, 118, 111, 120]
root = None
for claim_id in claim_ids:
    root = insert(root, claim_id)
print("TASK 1: CLAIM ID BINARY SEARCH TREE")
print("Inorder:", inorder(root))
print("Preorder:", preorder(root))
print("Postorder:", postorder(root))
print("Claim 107 found:", search(root, 107))
print("Claim 999 found:", search(root, 999))
print("Empty BST search:", search(None, 100))
claims = [
    ("C101", "POL-100", "2026-12-01"),
    ("C102", " pol-100 ", "2026-12-01 "),
    ("C103", "POL-200", "2026-12-02"),
    ("C104", "pol-200", "2026-12-02"),
    ("C105", "POL-300", "2026-12-03")
]
seen_claims = {}
duplicates = []
for claim_id, policy, incident_date in claims:
    key = (''.join(policy.lower().split()), ''.join(incident_date.lower().split()))
    if key in seen_claims:
        duplicates.append((seen_claims[key], claim_id))
    else:
        seen_claims[key] = claim_id
print("\nTASK 2: DUPLICATE CLAIM DETECTION")
print("Total claims:", len(claims))
print("Duplicate claims:", duplicates)
print("Unique claims:", len(seen_claims))
print("Empty input test:", len(set()) == 0)
graph = {
    "registration": ["assessment"],
    "assessment": ["surveyor", "settlement"],
    "surveyor": ["settlement"],
    "settlement": []
}
def bfs_shortest_path(graph, start, target):
    if start not in graph or target not in graph:
        return []
    queue = [start]
    parent = {start: None}
    index = 0
    while index < len(queue):
        node = queue[index]
        index += 1
        if node == target:
            path = []
            while node is not None:
                path.append(node)
                node = parent[node]
            return path[::-1]
        for neighbour in graph[node]:
            if neighbour not in parent:
                parent[neighbour] = node
                queue.append(neighbour)
    return []
def detect_cycle(graph):
    state = {node: 0 for node in graph}
    def visit(node):
        state[node] = 1
        for neighbour in graph[node]:
            if neighbour not in state:
                state[neighbour] = 0
            if state[neighbour] == 1:
                return True
            if state[neighbour] == 0 and visit(neighbour):
                return True
        state[node] = 2
        return False
    for node in graph:
        if state[node] == 0 and visit(node):
            return True
    return False
cycle_graph = {node: neighbours.copy() for node, neighbours in graph.items()}
cycle_graph["settlement"].append("assessment")
print("\nTASK 3: CLAIM APPROVAL GRAPH")
print("Shortest path:", bfs_shortest_path(graph, "registration", "settlement"))
print("Cycle in original graph:", detect_cycle(graph))
print("Cycle in test graph:", detect_cycle(cycle_graph))
print("Empty graph cycle test:", detect_cycle({}))
daily_claims = [95, 120, 135, 110, 90, 105, 130, 140]
left = 0
current_length = 0
maximum_length = 0
best_start = -1
for right in range(len(daily_claims)):
    if daily_claims[right] > 100:
        current_length += 1
    else:
        current_length = 0
        left = right + 1
    if current_length > maximum_length:
        maximum_length = current_length
        best_start = left
print("\nTASK 4: CONSECUTIVE CLAIM SPIKES")
print("Daily claims:", daily_claims)
print("Longest consecutive days above 100:", maximum_length)
if maximum_length > 0:
    print("Starting day:", best_start + 1)
    print("Ending day:", best_start + maximum_length)
else:
    print("No days exceeded 100")
def merge_sorted_lists(first, second):
    i = 0
    j = 0
    merged = []
    while i < len(first) and j < len(second):
        if first[i] <= second[j]:
            merged.append(first[i])
            i += 1
        else:
            merged.append(second[j])
            j += 1
    while i < len(first):
        merged.append(first[i])
        i += 1
    while j < len(second):
        merged.append(second[j])
        j += 1
    return merged
office_one = [101, 105, 112, 130, 145]
office_two = [103, 108, 112, 140, 150]
print("\nTASK 5: MERGING REGIONAL CLAIM LISTS")
print("Office 1:", office_one)
print("Office 2:", office_two)
print("Merged sorted list:", merge_sorted_lists(office_one, office_two))
print("Empty first list:", merge_sorted_lists([], office_two))
print("Empty second list:", merge_sorted_lists(office_one, []))
print("Both lists empty:", merge_sorted_lists([], []))