#!/usr/bin/env lua
--[[
  design_patterns.lua
  
  Implementation of 5+ Design Patterns Adapted to Lua
  
  Patterns Included:
  1. Singleton - Single instance with lazy initialization
  2. Factory - Object creation abstraction
  3. Observer - Event subscription/notification
  4. Strategy - Interchangeable algorithms
  5. Decorator - Dynamic behavior extension
  6. Builder - Step-by-step object construction
  
  Usage:
    lua design_patterns.lua
  
  Each pattern includes:
  - Lua-idiomatic implementation using metatables
  - Working examples
  - Comments explaining the pattern
--]]

print("=== Design Patterns in Lua ===\n")

-- ============================================================================
-- 1. SINGLETON PATTERN
-- ============================================================================
print("1. SINGLETON PATTERN")
print(string.rep("-", 50))

local Singleton = {}

function Singleton:getInstance()
  if not self.instance then
    self.instance = {
      data = {},
      created_at = os.time()
    }
    
    -- Add methods
    local mt = {
      __index = {
        set = function(self, key, value)
          self.data[key] = value
        end,
        get = function(self, key)
          return self.data[key]
        end,
        info = function(self)
          return string.format("Singleton created at %s", os.date("%c", self.created_at))
        end
      }
    }
    setmetatable(self.instance, mt)
  end
  
  return self.instance
end

-- Demo
local s1 = Singleton:getInstance()
local s2 = Singleton:getInstance()

s1:set("name", "Singleton Instance")
print("s1 name:", s1:get("name"))
print("s2 name:", s2:get("name"))
print("Same instance?", s1 == s2)
print(s1:info())
print()

-- ============================================================================
-- 2. FACTORY PATTERN
-- ============================================================================
print("2. FACTORY PATTERN")
print(string.rep("-", 50))

-- Abstract vehicle interface
local Vehicle = {}
Vehicle.__index = Vehicle

function Vehicle:new(type_name, wheels, max_speed)
  local self = setmetatable({}, Vehicle)
  self.type_name = type_name
  self.wheels = wheels
  self.max_speed = max_speed
  return self
end

function Vehicle:describe()
  return string.format("%s: %d wheels, max speed %d km/h", 
    self.type_name, self.wheels, self.max_speed)
end

-- Factory
local VehicleFactory = {}

function VehicleFactory:createVehicle(vehicle_type)
  if vehicle_type == "car" then
    return Vehicle:new("Car", 4, 180)
  elseif vehicle_type == "motorcycle" then
    return Vehicle:new("Motorcycle", 2, 200)
  elseif vehicle_type == "truck" then
    return Vehicle:new("Truck", 6, 120)
  elseif vehicle_type == "bicycle" then
    return Vehicle:new("Bicycle", 2, 30)
  else
    error("Unknown vehicle type: " .. tostring(vehicle_type))
  end
end

-- Demo
local vehicles = {"car", "motorcycle", "truck", "bicycle"}
for _, vtype in ipairs(vehicles) do
  local vehicle = VehicleFactory:createVehicle(vtype)
  print(vehicle:describe())
end
print()

-- ============================================================================
-- 3. OBSERVER PATTERN
-- ============================================================================
print("3. OBSERVER PATTERN")
print(string.rep("-", 50))

-- Subject (Observable)
local Subject = {}
Subject.__index = Subject

function Subject:new()
  local self = setmetatable({}, Subject)
  self.observers = {}
  self.state = nil
  return self
end

function Subject:attach(observer)
  table.insert(self.observers, observer)
end

function Subject:detach(observer)
  for i, obs in ipairs(self.observers) do
    if obs == observer then
      table.remove(self.observers, i)
      break
    end
  end
end

function Subject:notify()
  for _, observer in ipairs(self.observers) do
    observer:update(self.state)
  end
end

function Subject:setState(state)
  self.state = state
  self:notify()
end

-- Observer
local Observer = {}
Observer.__index = Observer

function Observer:new(name)
  local self = setmetatable({}, Observer)
  self.name = name
  return self
end

function Observer:update(state)
  print(string.format("  Observer '%s' notified. New state: %s", self.name, tostring(state)))
end

-- Demo
local subject = Subject:new()
local obs1 = Observer:new("Observer1")
local obs2 = Observer:new("Observer2")
local obs3 = Observer:new("Observer3")

subject:attach(obs1)
subject:attach(obs2)
subject:attach(obs3)

print("Setting state to 'ACTIVE':")
subject:setState("ACTIVE")

print("\nDetaching Observer2...")
subject:detach(obs2)

print("\nSetting state to 'IDLE':")
subject:setState("IDLE")
print()

-- ============================================================================
-- 4. STRATEGY PATTERN
-- ============================================================================
print("4. STRATEGY PATTERN")
print(string.rep("-", 50))

-- Strategy interface using functions
local SortStrategy = {}

SortStrategy.bubble = function(arr)
  local data = {table.unpack(arr)}
  local n = #data
  for i = 1, n do
    for j = 1, n - i do
      if data[j] > data[j + 1] then
        data[j], data[j + 1] = data[j + 1], data[j]
      end
    end
  end
  return data, "Bubble Sort"
end

SortStrategy.selection = function(arr)
  local data = {table.unpack(arr)}
  local n = #data
  for i = 1, n - 1 do
    local min_idx = i
    for j = i + 1, n do
      if data[j] < data[min_idx] then
        min_idx = j
      end
    end
    if min_idx ~= i then
      data[i], data[min_idx] = data[min_idx], data[i]
    end
  end
  return data, "Selection Sort"
end

SortStrategy.quick = function(arr)
  local data = {table.unpack(arr)}
  
  local function quicksort(arr, low, high)
    if low < high then
      local pivot = arr[high]
      local i = low - 1
      
      for j = low, high - 1 do
        if arr[j] <= pivot then
          i = i + 1
          arr[i], arr[j] = arr[j], arr[i]
        end
      end
      
      arr[i + 1], arr[high] = arr[high], arr[i + 1]
      local pi = i + 1
      
      quicksort(arr, low, pi - 1)
      quicksort(arr, pi + 1, high)
    end
  end
  
  quicksort(data, 1, #data)
  return data, "Quick Sort"
end

-- Context
local Sorter = {}
Sorter.__index = Sorter

function Sorter:new(strategy)
  local self = setmetatable({}, Sorter)
  self.strategy = strategy
  return self
end

function Sorter:setStrategy(strategy)
  self.strategy = strategy
end

function Sorter:sort(arr)
  return self.strategy(arr)
end

-- Demo
local data = {64, 34, 25, 12, 22, 11, 90}
print("Original data:", table.concat(data, ", "))

local sorter = Sorter:new(SortStrategy.bubble)
local sorted, method = sorter:sort(data)
print(string.format("%s: %s", method, table.concat(sorted, ", ")))

sorter:setStrategy(SortStrategy.selection)
sorted, method = sorter:sort(data)
print(string.format("%s: %s", method, table.concat(sorted, ", ")))

sorter:setStrategy(SortStrategy.quick)
sorted, method = sorter:sort(data)
print(string.format("%s: %s", method, table.concat(sorted, ", ")))
print()

-- ============================================================================
-- 5. DECORATOR PATTERN
-- ============================================================================
print("5. DECORATOR PATTERN")
print(string.rep("-", 50))

-- Component
local Coffee = {}
Coffee.__index = Coffee

function Coffee:new()
  local self = setmetatable({}, Coffee)
  return self
end

function Coffee:cost()
  return 5
end

function Coffee:description()
  return "Coffee"
end

-- Decorator base
local CoffeeDecorator = {}
CoffeeDecorator.__index = CoffeeDecorator

function CoffeeDecorator:new(coffee)
  local self = setmetatable({}, CoffeeDecorator)
  self.coffee = coffee
  return self
end

function CoffeeDecorator:cost()
  return self.coffee:cost()
end

function CoffeeDecorator:description()
  return self.coffee:description()
end

-- Concrete decorators
local MilkDecorator = setmetatable({}, {__index = CoffeeDecorator})
MilkDecorator.__index = MilkDecorator

function MilkDecorator:new(coffee)
  local self = CoffeeDecorator.new(self, coffee)
  setmetatable(self, MilkDecorator)
  return self
end

function MilkDecorator:cost()
  return self.coffee:cost() + 2
end

function MilkDecorator:description()
  return self.coffee:description() .. " + Milk"
end

local SugarDecorator = setmetatable({}, {__index = CoffeeDecorator})
SugarDecorator.__index = SugarDecorator

function SugarDecorator:new(coffee)
  local self = CoffeeDecorator.new(self, coffee)
  setmetatable(self, SugarDecorator)
  return self
end

function SugarDecorator:cost()
  return self.coffee:cost() + 1
end

function SugarDecorator:description()
  return self.coffee:description() .. " + Sugar"
end

local WhippedCreamDecorator = setmetatable({}, {__index = CoffeeDecorator})
WhippedCreamDecorator.__index = WhippedCreamDecorator

function WhippedCreamDecorator:new(coffee)
  local self = CoffeeDecorator.new(self, coffee)
  setmetatable(self, WhippedCreamDecorator)
  return self
end

function WhippedCreamDecorator:cost()
  return self.coffee:cost() + 3
end

function WhippedCreamDecorator:description()
  return self.coffee:description() .. " + Whipped Cream"
end

-- Demo
local coffee = Coffee:new()
print(string.format("%s: $%d", coffee:description(), coffee:cost()))

coffee = MilkDecorator:new(coffee)
print(string.format("%s: $%d", coffee:description(), coffee:cost()))

coffee = SugarDecorator:new(coffee)
print(string.format("%s: $%d", coffee:description(), coffee:cost()))

coffee = WhippedCreamDecorator:new(coffee)
print(string.format("%s: $%d", coffee:description(), coffee:cost()))
print()

-- ============================================================================
-- 6. BUILDER PATTERN
-- ============================================================================
print("6. BUILDER PATTERN")
print(string.rep("-", 50))

-- Product
local Computer = {}
Computer.__index = Computer

function Computer:new()
  local self = setmetatable({}, Computer)
  self.cpu = nil
  self.ram = nil
  self.storage = nil
  self.gpu = nil
  self.os = nil
  return self
end

function Computer:describe()
  return string.format([[
Computer Specifications:
  CPU: %s
  RAM: %s
  Storage: %s
  GPU: %s
  OS: %s
]], self.cpu or "Not set", self.ram or "Not set", self.storage or "Not set", 
    self.gpu or "Not set", self.os or "Not set")
end

-- Builder
local ComputerBuilder = {}
ComputerBuilder.__index = ComputerBuilder

function ComputerBuilder:new()
  local self = setmetatable({}, ComputerBuilder)
  self.computer = Computer:new()
  return self
end

function ComputerBuilder:setCPU(cpu)
  self.computer.cpu = cpu
  return self -- Method chaining
end

function ComputerBuilder:setRAM(ram)
  self.computer.ram = ram
  return self
end

function ComputerBuilder:setStorage(storage)
  self.computer.storage = storage
  return self
end

function ComputerBuilder:setGPU(gpu)
  self.computer.gpu = gpu
  return self
end

function ComputerBuilder:setOS(os)
  self.computer.os = os
  return self
end

function ComputerBuilder:build()
  return self.computer
end

-- Director (optional convenience)
local ComputerDirector = {}

function ComputerDirector:buildGamingPC(builder)
  return builder
    :setCPU("Intel i9-13900K")
    :setRAM("32GB DDR5")
    :setStorage("2TB NVMe SSD")
    :setGPU("NVIDIA RTX 4090")
    :setOS("Windows 11")
    :build()
end

function ComputerDirector:buildOfficePc(builder)
  return builder
    :setCPU("Intel i5-12400")
    :setRAM("16GB DDR4")
    :setStorage("512GB SSD")
    :setGPU("Integrated")
    :setOS("Windows 11 Pro")
    :build()
end

-- Demo
print("Building custom computer:")
local custom = ComputerBuilder:new()
  :setCPU("AMD Ryzen 9 7950X")
  :setRAM("64GB DDR5")
  :setStorage("4TB NVMe SSD")
  :setGPU("AMD Radeon RX 7900 XTX")
  :setOS("Linux")
  :build()

print(custom:describe())

print("\nBuilding gaming PC with director:")
local gaming = ComputerDirector:buildGamingPC(ComputerBuilder:new())
print(gaming:describe())

print("\nBuilding office PC with director:")
local office = ComputerDirector:buildOfficePc(ComputerBuilder:new())
print(office:describe())

print("\n=== All Design Patterns Demonstrated Successfully ===")
