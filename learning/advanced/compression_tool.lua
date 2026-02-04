#!/usr/bin/env lua
--[[
  compression_tool.lua
  
  Huffman Coding Compression/Decompression Tool
  
  Features:
  - Huffman tree construction
  - Text compression
  - Decompression
  - Compression statistics
  - CLI interface
  
  Algorithm:
  1. Calculate character frequencies
  2. Build Huffman tree using priority queue
  3. Generate prefix-free codes
  4. Encode text with binary codes
  5. Decode using tree traversal
  
  Usage:
    lua compression_tool.lua
    lua compression_tool.lua compress "text to compress"
    lua compression_tool.lua demo
--]]

-- ============================================================================
-- PRIORITY QUEUE (MIN-HEAP)
-- ============================================================================

local PriorityQueue = {}
PriorityQueue.__index = PriorityQueue

function PriorityQueue:new()
  local self = setmetatable({}, PriorityQueue)
  self.heap = {}
  return self
end

function PriorityQueue:push(priority, value)
  local node = {priority = priority, value = value}
  table.insert(self.heap, node)
  self:bubbleUp(#self.heap)
end

function PriorityQueue:pop()
  if #self.heap == 0 then return nil end
  
  local min = self.heap[1]
  self.heap[1] = self.heap[#self.heap]
  table.remove(self.heap)
  
  if #self.heap > 0 then
    self:bubbleDown(1)
  end
  
  return min.priority, min.value
end

function PriorityQueue:size()
  return #self.heap
end

function PriorityQueue:bubbleUp(index)
  if index <= 1 then return end
  
  local parent = math.floor(index / 2)
  
  if self.heap[index].priority < self.heap[parent].priority then
    self.heap[index], self.heap[parent] = self.heap[parent], self.heap[index]
    self:bubbleUp(parent)
  end
end

function PriorityQueue:bubbleDown(index)
  local left = index * 2
  local right = index * 2 + 1
  local smallest = index
  
  if left <= #self.heap and self.heap[left].priority < self.heap[smallest].priority then
    smallest = left
  end
  
  if right <= #self.heap and self.heap[right].priority < self.heap[smallest].priority then
    smallest = right
  end
  
  if smallest ~= index then
    self.heap[index], self.heap[smallest] = self.heap[smallest], self.heap[index]
    self:bubbleDown(smallest)
  end
end

-- ============================================================================
-- HUFFMAN NODE
-- ============================================================================

local HuffmanNode = {}
HuffmanNode.__index = HuffmanNode

function HuffmanNode:new(char, freq)
  local self = setmetatable({}, HuffmanNode)
  self.char = char
  self.freq = freq
  self.left = nil
  self.right = nil
  return self
end

function HuffmanNode:isLeaf()
  return self.left == nil and self.right == nil
end

-- ============================================================================
-- HUFFMAN CODER
-- ============================================================================

local HuffmanCoder = {}
HuffmanCoder.__index = HuffmanCoder

function HuffmanCoder:new()
  local self = setmetatable({}, HuffmanCoder)
  self.root = nil
  self.codes = {}
  self.reverse_codes = {}
  return self
end

-- Calculate character frequencies
function HuffmanCoder:calculateFrequencies(text)
  local frequencies = {}
  
  for i = 1, #text do
    local char = text:sub(i, i)
    frequencies[char] = (frequencies[char] or 0) + 1
  end
  
  return frequencies
end

-- Build Huffman tree
function HuffmanCoder:buildTree(frequencies)
  local pq = PriorityQueue:new()
  
  -- Create leaf nodes
  for char, freq in pairs(frequencies) do
    local node = HuffmanNode:new(char, freq)
    pq:push(freq, node)
  end
  
  -- Build tree
  while pq:size() > 1 do
    local freq1, node1 = pq:pop()
    local freq2, node2 = pq:pop()
    
    local parent = HuffmanNode:new(nil, freq1 + freq2)
    parent.left = node1
    parent.right = node2
    
    pq:push(parent.freq, parent)
  end
  
  local _, root = pq:pop()
  self.root = root
end

-- Generate codes from tree
function HuffmanCoder:generateCodes(node, code)
  node = node or self.root
  code = code or ""
  
  if not node then return end
  
  if node:isLeaf() then
    self.codes[node.char] = code
    self.reverse_codes[code] = node.char
  else
    self:generateCodes(node.left, code .. "0")
    self:generateCodes(node.right, code .. "1")
  end
end

-- Train on text
function HuffmanCoder:train(text)
  if #text == 0 then
    error("Cannot train on empty text")
  end
  
  local frequencies = self:calculateFrequencies(text)
  
  -- Special case: single character
  if next(frequencies, next(frequencies)) == nil then
    local char = next(frequencies)
    self.codes[char] = "0"
    self.reverse_codes["0"] = char
    return
  end
  
  self:buildTree(frequencies)
  self:generateCodes()
end

-- Compress text
function HuffmanCoder:compress(text)
  if #self.codes == 0 then
    self:train(text)
  end
  
  local compressed = {}
  
  for i = 1, #text do
    local char = text:sub(i, i)
    local code = self.codes[char]
    
    if not code then
      error("Character not in codebook: " .. char)
    end
    
    table.insert(compressed, code)
  end
  
  return table.concat(compressed)
end

-- Decompress binary string
function HuffmanCoder:decompress(binary)
  local decompressed = {}
  local code = ""
  
  for i = 1, #binary do
    code = code .. binary:sub(i, i)
    
    local char = self.reverse_codes[code]
    if char then
      table.insert(decompressed, char)
      code = ""
    end
  end
  
  if code ~= "" then
    error("Invalid compressed data: incomplete code at end")
  end
  
  return table.concat(decompressed)
end

-- Get compression statistics
function HuffmanCoder:getStats(original_text, compressed_binary)
  local original_bits = #original_text * 8
  local compressed_bits = #compressed_binary
  local ratio = compressed_bits / original_bits
  local space_saved = 100 - (ratio * 100)
  
  return {
    original_size = original_bits,
    compressed_size = compressed_bits,
    compression_ratio = ratio,
    space_saved = space_saved
  }
end

-- Print codebook
function HuffmanCoder:printCodes()
  print("Huffman Codes:")
  
  -- Sort by character
  local chars = {}
  for char in pairs(self.codes) do
    table.insert(chars, char)
  end
  table.sort(chars)
  
  for _, char in ipairs(chars) do
    local display_char = char
    if char == " " then
      display_char = "<space>"
    elseif char == "\n" then
      display_char = "<newline>"
    elseif char == "\t" then
      display_char = "<tab>"
    end
    
    print(string.format("  '%s' -> %s (length: %d)", 
      display_char, self.codes[char], #self.codes[char]))
  end
end

-- ============================================================================
-- CLI INTERFACE
-- ============================================================================

local function printUsage()
  print([[
Huffman Compression Tool

Usage:
  lua compression_tool.lua                    Run demo
  lua compression_tool.lua demo               Run demo
  lua compression_tool.lua compress <text>    Compress text
  lua compression_tool.lua stats <text>       Show compression stats

Examples:
  lua compression_tool.lua compress "hello world"
  lua compression_tool.lua stats "the quick brown fox"
]])
end

local function runDemo()
  print("=== Huffman Compression Demo ===\n")
  
  -- Demo 1: Simple text
  print("1. Simple Text Compression")
  print(string.rep("-", 60))
  
  local text1 = "hello world"
  print("Original text: '" .. text1 .. "'")
  print("Original size: " .. (#text1 * 8) .. " bits (" .. #text1 .. " bytes)")
  
  local coder1 = HuffmanCoder:new()
  coder1:train(text1)
  
  print()
  coder1:printCodes()
  
  local compressed1 = coder1:compress(text1)
  print("\nCompressed (binary): " .. compressed1)
  print("Compressed size: " .. #compressed1 .. " bits")
  
  local decompressed1 = coder1:decompress(compressed1)
  print("Decompressed: '" .. decompressed1 .. "'")
  print("Match: " .. tostring(text1 == decompressed1))
  
  local stats1 = coder1:getStats(text1, compressed1)
  print(string.format("\nCompression ratio: %.2f%%", stats1.compression_ratio * 100))
  print(string.format("Space saved: %.2f%%", stats1.space_saved))
  print()
  
  -- Demo 2: Repeated characters
  print("\n2. Highly Compressible Text")
  print(string.rep("-", 60))
  
  local text2 = "aaaaaabbbbcccdde"
  print("Original text: '" .. text2 .. "'")
  print("Original size: " .. (#text2 * 8) .. " bits")
  
  local coder2 = HuffmanCoder:new()
  coder2:train(text2)
  
  print()
  coder2:printCodes()
  
  local compressed2 = coder2:compress(text2)
  print("\nCompressed (binary): " .. compressed2)
  print("Compressed size: " .. #compressed2 .. " bits")
  
  local stats2 = coder2:getStats(text2, compressed2)
  print(string.format("\nCompression ratio: %.2f%%", stats2.compression_ratio * 100))
  print(string.format("Space saved: %.2f%%", stats2.space_saved))
  print()
  
  -- Demo 3: Longer text
  print("\n3. Longer Text (Lorem Ipsum)")
  print(string.rep("-", 60))
  
  local text3 = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. " ..
                "Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua."
  
  print("Original text length: " .. #text3 .. " characters")
  print("Original size: " .. (#text3 * 8) .. " bits")
  
  local coder3 = HuffmanCoder:new()
  coder3:train(text3)
  
  local compressed3 = coder3:compress(text3)
  print("Compressed size: " .. #compressed3 .. " bits")
  
  local decompressed3 = coder3:decompress(compressed3)
  print("Decompression successful: " .. tostring(text3 == decompressed3))
  
  local stats3 = coder3:getStats(text3, compressed3)
  print(string.format("\nCompression ratio: %.2f%%", stats3.compression_ratio * 100))
  print(string.format("Space saved: %.2f%%", stats3.space_saved))
  
  print("\n" .. string.rep("=", 60))
  print("Huffman coding works best with:")
  print("  • Text with repeated characters")
  print("  • Non-uniform character distributions")
  print("  • Larger texts (better amortization)")
  print()
  
  -- Demo 4: Frequency analysis
  print("\n4. Frequency Analysis")
  print(string.rep("-", 60))
  
  local text4 = "Mississippi River"
  local freqs = coder1:calculateFrequencies(text4)
  
  print("Text: '" .. text4 .. "'")
  print("\nCharacter frequencies:")
  
  local freq_list = {}
  for char, freq in pairs(freqs) do
    table.insert(freq_list, {char = char, freq = freq})
  end
  table.sort(freq_list, function(a, b) return a.freq > b.freq end)
  
  for _, item in ipairs(freq_list) do
    local display = item.char == " " and "<space>" or item.char
    local bar = string.rep("█", item.freq)
    print(string.format("  '%s': %2d %s", display, item.freq, bar))
  end
  
  print("\n=== Demo Complete ===")
end

-- ============================================================================
-- MAIN
-- ============================================================================

local function main()
  local command = arg[1]
  
  if not command or command == "demo" then
    runDemo()
  elseif command == "help" then
    printUsage()
  elseif command == "compress" then
    local text = arg[2]
    
    if not text then
      print("Error: No text provided")
      printUsage()
      return
    end
    
    print("Original: '" .. text .. "'")
    
    local coder = HuffmanCoder:new()
    local compressed = coder:compress(text)
    
    print("Compressed: " .. compressed)
    print("Size: " .. #compressed .. " bits (was " .. (#text * 8) .. " bits)")
    
    local decompressed = coder:decompress(compressed)
    print("Decompressed: '" .. decompressed .. "'")
    print("Match: " .. tostring(text == decompressed))
    
  elseif command == "stats" then
    local text = arg[2]
    
    if not text then
      print("Error: No text provided")
      printUsage()
      return
    end
    
    local coder = HuffmanCoder:new()
    local compressed = coder:compress(text)
    local stats = coder:getStats(text, compressed)
    
    print("Compression Statistics:")
    print(string.format("  Original size: %d bits", stats.original_size))
    print(string.format("  Compressed size: %d bits", stats.compressed_size))
    print(string.format("  Compression ratio: %.2f%%", stats.compression_ratio * 100))
    print(string.format("  Space saved: %.2f%%", stats.space_saved))
    
    print()
    coder:printCodes()
    
  else
    print("Error: Unknown command '" .. command .. "'")
    printUsage()
  end
end

main()
