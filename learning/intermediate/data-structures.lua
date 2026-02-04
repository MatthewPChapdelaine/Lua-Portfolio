-- Data Structures - Linked List, Binary Search Tree, Hash Map
--
-- Run: lua data-structures.lua

-- Linked List
LinkedList = {}
LinkedList.__index = LinkedList

function LinkedList.new()
    return setmetatable({head = nil}, LinkedList)
end

function LinkedList:append(value)
    local newNode = {value = value, next = nil}
    if not self.head then
        self.head = newNode
        return
    end
    
    local current = self.head
    while current.next do
        current = current.next
    end
    current.next = newNode
end

function LinkedList:prepend(value)
    local newNode = {value = value, next = self.head}
    self.head = newNode
end

function LinkedList:find(value)
    local current = self.head
    while current do
        if current.value == value then return true end
        current = current.next
    end
    return false
end

function LinkedList:toList()
    local result = {}
    local current = self.head
    while current do
        table.insert(result, current.value)
        current = current.next
    end
    return result
end

-- Binary Search Tree
BST = {}
BST.__index = BST

function BST.new()
    return setmetatable({root = nil}, BST)
end

function BST:insert(value)
    self.root = self:insertNode(self.root, value)
end

function BST:insertNode(node, value)
    if not node then
        return {value = value, left = nil, right = nil}
    end
    
    if value < node.value then
        node.left = self:insertNode(node.left, value)
    elseif value > node.value then
        node.right = self:insertNode(node.right, value)
    end
    
    return node
end

function BST:search(value)
    return self:searchNode(self.root, value)
end

function BST:searchNode(node, value)
    if not node then return false end
    if value == node.value then return true end
    
    if value < node.value then
        return self:searchNode(node.left, value)
    else
        return self:searchNode(node.right, value)
    end
end

function BST:inorderTraversal()
    local result = {}
    self:inorder(self.root, result)
    return result
end

function BST:inorder(node, result)
    if node then
        self:inorder(node.left, result)
        table.insert(result, node.value)
        self:inorder(node.right, result)
    end
end

-- HashMap (simple implementation)
HashMap = {}
HashMap.__index = HashMap

function HashMap.new()
    return setmetatable({data = {}, size = 0}, HashMap)
end

function HashMap:put(key, value)
    if not self.data[key] then
        self.size = self.size + 1
    end
    self.data[key] = value
end

function HashMap:get(key)
    return self.data[key]
end

function HashMap:remove(key)
    if self.data[key] then
        self.data[key] = nil
        self.size = self.size - 1
        return true
    end
    return false
end

print("=== Data Structures Demo ===\n")

-- Linked List
print("1. Linked List:")
local list = LinkedList.new()
list:append(10)
list:append(20)
list:append(30)
list:prepend(5)
print("   List: " .. table.concat(list:toList(), " -> "))
print("   Find 20: " .. (list:find(20) and "Found" or "Not found") .. "\n")

-- BST
print("2. Binary Search Tree:")
local bst = BST.new()
local values = {50, 30, 70, 20, 40, 60, 80}
for _, v in ipairs(values) do bst:insert(v) end
print("   Inserted: " .. table.concat(values, ", "))
print("   Inorder: " .. table.concat(bst:inorderTraversal(), ", "))
print("   Search 40: " .. (bst:search(40) and "Found" or "Not found") .. "\n")

-- HashMap
print("3. Hash Map:")
local map = HashMap.new()
map:put("name", "Alice")
map:put("age", "28")
map:put("city", "New York")
print("   Size: " .. map.size)
print("   Get 'name': " .. map:get("name"))
map:remove("age")
print("   After remove, size: " .. map.size)

print("\n✓ Demo complete")
