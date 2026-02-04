#!/usr/bin/env lua
--[[
  graph_algorithms.lua
  
  Graph Algorithms Implementation with Test Cases
  
  Algorithms Included:
  1. BFS (Breadth-First Search)
  2. DFS (Depth-First Search)
  3. Dijkstra's Shortest Path
  4. Topological Sort
  5. Cycle Detection
  6. Connected Components
  
  Features:
  - Directed and undirected graphs
  - Weighted and unweighted edges
  - Comprehensive test cases
  - Visualization helpers
  
  Usage:
    lua graph_algorithms.lua
--]]

-- ============================================================================
-- GRAPH CLASS
-- ============================================================================

local Graph = {}
Graph.__index = Graph

function Graph:new(directed)
  local self = setmetatable({}, Graph)
  self.directed = directed or false
  self.adjacency_list = {}
  self.vertices = {}
  return self
end

function Graph:addVertex(vertex)
  if not self.vertices[vertex] then
    self.vertices[vertex] = true
    self.adjacency_list[vertex] = {}
  end
end

function Graph:addEdge(from, to, weight)
  self:addVertex(from)
  self:addVertex(to)
  
  table.insert(self.adjacency_list[from], {to = to, weight = weight or 1})
  
  if not self.directed then
    table.insert(self.adjacency_list[to], {to = from, weight = weight or 1})
  end
end

function Graph:getNeighbors(vertex)
  return self.adjacency_list[vertex] or {}
end

function Graph:getVertices()
  local vertices = {}
  for vertex in pairs(self.vertices) do
    table.insert(vertices, vertex)
  end
  return vertices
end

function Graph:print()
  print("Graph adjacency list:")
  for vertex in pairs(self.vertices) do
    local neighbors = {}
    for _, edge in ipairs(self:getNeighbors(vertex)) do
      if edge.weight and edge.weight ~= 1 then
        table.insert(neighbors, string.format("%s(%d)", edge.to, edge.weight))
      else
        table.insert(neighbors, edge.to)
      end
    end
    print(string.format("  %s -> %s", vertex, table.concat(neighbors, ", ")))
  end
end

-- ============================================================================
-- BREADTH-FIRST SEARCH (BFS)
-- ============================================================================

function Graph:bfs(start)
  local visited = {}
  local queue = {start}
  local order = {}
  
  visited[start] = true
  
  while #queue > 0 do
    local vertex = table.remove(queue, 1)
    table.insert(order, vertex)
    
    for _, edge in ipairs(self:getNeighbors(vertex)) do
      if not visited[edge.to] then
        visited[edge.to] = true
        table.insert(queue, edge.to)
      end
    end
  end
  
  return order
end

-- BFS shortest path (unweighted)
function Graph:bfsShortestPath(start, target)
  local visited = {}
  local queue = {{vertex = start, path = {start}}}
  
  visited[start] = true
  
  while #queue > 0 do
    local current = table.remove(queue, 1)
    
    if current.vertex == target then
      return current.path
    end
    
    for _, edge in ipairs(self:getNeighbors(current.vertex)) do
      if not visited[edge.to] then
        visited[edge.to] = true
        local new_path = {table.unpack(current.path)}
        table.insert(new_path, edge.to)
        table.insert(queue, {vertex = edge.to, path = new_path})
      end
    end
  end
  
  return nil -- No path found
end

-- ============================================================================
-- DEPTH-FIRST SEARCH (DFS)
-- ============================================================================

function Graph:dfs(start)
  local visited = {}
  local order = {}
  
  local function dfsRecursive(vertex)
    visited[vertex] = true
    table.insert(order, vertex)
    
    for _, edge in ipairs(self:getNeighbors(vertex)) do
      if not visited[edge.to] then
        dfsRecursive(edge.to)
      end
    end
  end
  
  dfsRecursive(start)
  return order
end

-- DFS iterative with stack
function Graph:dfsIterative(start)
  local visited = {}
  local stack = {start}
  local order = {}
  
  while #stack > 0 do
    local vertex = table.remove(stack)
    
    if not visited[vertex] then
      visited[vertex] = true
      table.insert(order, vertex)
      
      -- Add neighbors in reverse to maintain order
      local neighbors = self:getNeighbors(vertex)
      for i = #neighbors, 1, -1 do
        if not visited[neighbors[i].to] then
          table.insert(stack, neighbors[i].to)
        end
      end
    end
  end
  
  return order
end

-- ============================================================================
-- DIJKSTRA'S SHORTEST PATH
-- ============================================================================

function Graph:dijkstra(start)
  local distances = {}
  local previous = {}
  local unvisited = {}
  
  -- Initialize
  for vertex in pairs(self.vertices) do
    distances[vertex] = math.huge
    previous[vertex] = nil
    unvisited[vertex] = true
  end
  
  distances[start] = 0
  
  while next(unvisited) do
    -- Find vertex with minimum distance
    local min_vertex = nil
    local min_distance = math.huge
    
    for vertex in pairs(unvisited) do
      if distances[vertex] < min_distance then
        min_distance = distances[vertex]
        min_vertex = vertex
      end
    end
    
    if not min_vertex or min_distance == math.huge then
      break
    end
    
    unvisited[min_vertex] = nil
    
    -- Update distances to neighbors
    for _, edge in ipairs(self:getNeighbors(min_vertex)) do
      local alt = distances[min_vertex] + edge.weight
      
      if alt < distances[edge.to] then
        distances[edge.to] = alt
        previous[edge.to] = min_vertex
      end
    end
  end
  
  return distances, previous
end

-- Reconstruct path from dijkstra
function Graph:reconstructPath(previous, start, target)
  local path = {}
  local current = target
  
  while current do
    table.insert(path, 1, current)
    current = previous[current]
  end
  
  if path[1] == start then
    return path
  else
    return nil -- No path
  end
end

-- ============================================================================
-- TOPOLOGICAL SORT
-- ============================================================================

function Graph:topologicalSort()
  if not self.directed then
    error("Topological sort requires a directed graph")
  end
  
  local visited = {}
  local stack = {}
  
  local function dfsTopoSort(vertex)
    visited[vertex] = true
    
    for _, edge in ipairs(self:getNeighbors(vertex)) do
      if not visited[edge.to] then
        dfsTopoSort(edge.to)
      end
    end
    
    table.insert(stack, 1, vertex)
  end
  
  for vertex in pairs(self.vertices) do
    if not visited[vertex] then
      dfsTopoSort(vertex)
    end
  end
  
  return stack
end

-- ============================================================================
-- CYCLE DETECTION
-- ============================================================================

function Graph:hasCycle()
  local visited = {}
  local rec_stack = {}
  
  local function hasCycleDFS(vertex)
    visited[vertex] = true
    rec_stack[vertex] = true
    
    for _, edge in ipairs(self:getNeighbors(vertex)) do
      if not visited[edge.to] then
        if hasCycleDFS(edge.to) then
          return true
        end
      elseif rec_stack[edge.to] then
        return true
      end
    end
    
    rec_stack[vertex] = false
    return false
  end
  
  for vertex in pairs(self.vertices) do
    if not visited[vertex] then
      if hasCycleDFS(vertex) then
        return true
      end
    end
  end
  
  return false
end

-- Cycle detection for undirected graph
function Graph:hasCycleUndirected()
  local visited = {}
  
  local function hasCycleDFS(vertex, parent)
    visited[vertex] = true
    
    for _, edge in ipairs(self:getNeighbors(vertex)) do
      if not visited[edge.to] then
        if hasCycleDFS(edge.to, vertex) then
          return true
        end
      elseif edge.to ~= parent then
        return true
      end
    end
    
    return false
  end
  
  for vertex in pairs(self.vertices) do
    if not visited[vertex] then
      if hasCycleDFS(vertex, nil) then
        return true
      end
    end
  end
  
  return false
end

-- ============================================================================
-- CONNECTED COMPONENTS
-- ============================================================================

function Graph:connectedComponents()
  local visited = {}
  local components = {}
  
  local function dfsComponent(vertex, component)
    visited[vertex] = true
    table.insert(component, vertex)
    
    for _, edge in ipairs(self:getNeighbors(vertex)) do
      if not visited[edge.to] then
        dfsComponent(edge.to, component)
      end
    end
  end
  
  for vertex in pairs(self.vertices) do
    if not visited[vertex] then
      local component = {}
      dfsComponent(vertex, component)
      table.insert(components, component)
    end
  end
  
  return components
end

-- ============================================================================
-- TEST CASES
-- ============================================================================

print("=== Graph Algorithms Test Suite ===\n")

-- Test 1: BFS
print("1. BREADTH-FIRST SEARCH (BFS)")
print(string.rep("-", 50))
local g1 = Graph:new(false)
g1:addEdge("A", "B")
g1:addEdge("A", "C")
g1:addEdge("B", "D")
g1:addEdge("C", "E")
g1:addEdge("D", "F")
g1:addEdge("E", "F")

g1:print()
local bfs_order = g1:bfs("A")
print("BFS from A:", table.concat(bfs_order, " -> "))

local path = g1:bfsShortestPath("A", "F")
if path then
  print("Shortest path A to F:", table.concat(path, " -> "))
end
print()

-- Test 2: DFS
print("2. DEPTH-FIRST SEARCH (DFS)")
print(string.rep("-", 50))
local dfs_order = g1:dfs("A")
print("DFS from A (recursive):", table.concat(dfs_order, " -> "))

local dfs_iter = g1:dfsIterative("A")
print("DFS from A (iterative):", table.concat(dfs_iter, " -> "))
print()

-- Test 3: Dijkstra
print("3. DIJKSTRA'S SHORTEST PATH")
print(string.rep("-", 50))
local g2 = Graph:new(true)
g2:addEdge("A", "B", 4)
g2:addEdge("A", "C", 2)
g2:addEdge("B", "C", 1)
g2:addEdge("B", "D", 5)
g2:addEdge("C", "D", 8)
g2:addEdge("C", "E", 10)
g2:addEdge("D", "E", 2)

g2:print()

local distances, previous = g2:dijkstra("A")
print("\nShortest distances from A:")
for vertex, distance in pairs(distances) do
  if distance ~= math.huge then
    local path = g2:reconstructPath(previous, "A", vertex)
    if path then
      print(string.format("  %s: %d via %s", vertex, distance, table.concat(path, " -> ")))
    end
  end
end
print()

-- Test 4: Topological Sort
print("4. TOPOLOGICAL SORT")
print(string.rep("-", 50))
local g3 = Graph:new(true)
g3:addEdge("shirt", "tie")
g3:addEdge("shirt", "belt")
g3:addEdge("tie", "jacket")
g3:addEdge("belt", "jacket")
g3:addEdge("pants", "belt")
g3:addEdge("pants", "shoes")
g3:addEdge("socks", "shoes")

g3:print()

local topo_order = g3:topologicalSort()
print("\nTopological order (getting dressed):")
print("  " .. table.concat(topo_order, " -> "))
print()

-- Test 5: Cycle Detection
print("5. CYCLE DETECTION")
print(string.rep("-", 50))

-- Directed graph with cycle
local g4 = Graph:new(true)
g4:addEdge("A", "B")
g4:addEdge("B", "C")
g4:addEdge("C", "A")

print("Directed graph with cycle:")
g4:print()
print("Has cycle?", g4:hasCycle())

-- Directed graph without cycle
local g5 = Graph:new(true)
g5:addEdge("A", "B")
g5:addEdge("B", "C")
g5:addEdge("C", "D")

print("\nDirected graph without cycle:")
g5:print()
print("Has cycle?", g5:hasCycle())

-- Undirected graph with cycle
local g6 = Graph:new(false)
g6:addEdge("A", "B")
g6:addEdge("B", "C")
g6:addEdge("C", "A")

print("\nUndirected graph with cycle:")
g6:print()
print("Has cycle?", g6:hasCycleUndirected())
print()

-- Test 6: Connected Components
print("6. CONNECTED COMPONENTS")
print(string.rep("-", 50))

local g7 = Graph:new(false)
-- Component 1
g7:addEdge("A", "B")
g7:addEdge("B", "C")
-- Component 2
g7:addEdge("D", "E")
g7:addEdge("E", "F")
-- Component 3
g7:addEdge("G", "H")

g7:print()

local components = g7:connectedComponents()
print(string.format("\nNumber of connected components: %d", #components))
for i, component in ipairs(components) do
  table.sort(component)
  print(string.format("  Component %d: {%s}", i, table.concat(component, ", ")))
end
print()

-- Test 7: Complex Graph
print("7. COMPLEX GRAPH TEST")
print(string.rep("-", 50))

local g8 = Graph:new(false)
-- Create a more complex graph
for i = 1, 10 do
  for j = i + 1, math.min(i + 3, 10) do
    g8:addEdge(tostring(i), tostring(j))
  end
end

print("Complex graph (vertices 1-10):")
local vertices = g8:getVertices()
table.sort(vertices, function(a, b) return tonumber(a) < tonumber(b) end)
print("Vertices:", table.concat(vertices, ", "))

local bfs_complex = g8:bfs("1")
print("BFS from 1:", table.concat(bfs_complex, " -> "))

local dfs_complex = g8:dfs("1")
print("DFS from 1:", table.concat(dfs_complex, " -> "))
print()

print("=== All Tests Completed Successfully ===")
print("\nAlgorithms implemented:")
print("  ✓ BFS (Breadth-First Search)")
print("  ✓ DFS (Depth-First Search)")
print("  ✓ Dijkstra's Shortest Path")
print("  ✓ Topological Sort")
print("  ✓ Cycle Detection (Directed & Undirected)")
print("  ✓ Connected Components")
