#!/usr/bin/env lua
--[[
  memory_pool.lua
  
  Object Pool Pattern with Table Reuse
  
  Features:
  - Object pooling for performance optimization
  - Automatic pool expansion
  - Memory statistics
  - Performance benchmarks
  - Generic reusable pool
  
  Use Cases:
  - Game object management
  - Particle systems
  - Request/response objects
  - Any scenario with frequent object creation/destruction
  
  Usage:
    lua memory_pool.lua
--]]

-- ============================================================================
-- OBJECT POOL
-- ============================================================================

local ObjectPool = {}
ObjectPool.__index = ObjectPool

function ObjectPool:new(factory, reset, initial_size)
  local self = setmetatable({}, ObjectPool)
  
  self.factory = factory or function() return {} end
  self.reset = reset or function(obj) 
    for k in pairs(obj) do
      obj[k] = nil
    end
  end
  
  self.available = {}
  self.in_use = {}
  
  self.stats = {
    created = 0,
    acquired = 0,
    released = 0,
    reused = 0,
    peak_usage = 0
  }
  
  -- Pre-populate pool
  initial_size = initial_size or 10
  for i = 1, initial_size do
    table.insert(self.available, self.factory())
    self.stats.created = self.stats.created + 1
  end
  
  return self
end

-- Acquire object from pool
function ObjectPool:acquire()
  local obj
  
  if #self.available > 0 then
    obj = table.remove(self.available)
    self.stats.reused = self.stats.reused + 1
  else
    obj = self.factory()
    self.stats.created = self.stats.created + 1
  end
  
  self.in_use[obj] = true
  self.stats.acquired = self.stats.acquired + 1
  
  local current_usage = self:getUsageCount()
  if current_usage > self.stats.peak_usage then
    self.stats.peak_usage = current_usage
  end
  
  return obj
end

-- Release object back to pool
function ObjectPool:release(obj)
  if not self.in_use[obj] then
    error("Object not from this pool or already released")
  end
  
  self.in_use[obj] = nil
  self.reset(obj)
  table.insert(self.available, obj)
  
  self.stats.released = self.stats.released + 1
end

-- Release all in-use objects
function ObjectPool:releaseAll()
  for obj in pairs(self.in_use) do
    self.in_use[obj] = nil
    self.reset(obj)
    table.insert(self.available, obj)
    self.stats.released = self.stats.released + 1
  end
end

-- Get pool statistics
function ObjectPool:getStats()
  return {
    available = #self.available,
    in_use = self:getUsageCount(),
    total = #self.available + self:getUsageCount(),
    created = self.stats.created,
    acquired = self.stats.acquired,
    released = self.stats.released,
    reused = self.stats.reused,
    peak_usage = self.stats.peak_usage,
    reuse_rate = self.stats.reused / math.max(self.stats.acquired, 1)
  }
end

function ObjectPool:getUsageCount()
  local count = 0
  for _ in pairs(self.in_use) do
    count = count + 1
  end
  return count
end

function ObjectPool:printStats()
  local stats = self:getStats()
  
  print("Pool Statistics:")
  print(string.format("  Total objects: %d", stats.total))
  print(string.format("  Available: %d", stats.available))
  print(string.format("  In use: %d", stats.in_use))
  print(string.format("  Peak usage: %d", stats.peak_usage))
  print(string.format("  Created: %d", stats.created))
  print(string.format("  Acquired: %d", stats.acquired))
  print(string.format("  Released: %d", stats.released))
  print(string.format("  Reused: %d", stats.reused))
  print(string.format("  Reuse rate: %.2f%%", stats.reuse_rate * 100))
end

-- ============================================================================
-- SPECIALIZED POOLS
-- ============================================================================

-- Vector2D Pool
local Vector2DPool = {}

function Vector2DPool:new(initial_size)
  local factory = function()
    return {x = 0, y = 0}
  end
  
  local reset = function(vec)
    vec.x = 0
    vec.y = 0
  end
  
  return ObjectPool:new(factory, reset, initial_size)
end

-- Particle Pool
local ParticlePool = {}

function ParticlePool:new(initial_size)
  local factory = function()
    return {
      x = 0,
      y = 0,
      vx = 0,
      vy = 0,
      life = 0,
      color = {r = 255, g = 255, b = 255}
    }
  end
  
  local reset = function(particle)
    particle.x = 0
    particle.y = 0
    particle.vx = 0
    particle.vy = 0
    particle.life = 0
    particle.color.r = 255
    particle.color.g = 255
    particle.color.b = 255
  end
  
  return ObjectPool:new(factory, reset, initial_size)
end

-- Generic table pool
local TablePool = {}

function TablePool:new(initial_size)
  local factory = function()
    return {}
  end
  
  local reset = function(tbl)
    for k in pairs(tbl) do
      tbl[k] = nil
    end
  end
  
  return ObjectPool:new(factory, reset, initial_size)
end

-- ============================================================================
-- PERFORMANCE BENCHMARKS
-- ============================================================================

local function benchmark(name, iterations, func)
  collectgarbage("collect")
  
  local start_time = os.clock()
  local start_memory = collectgarbage("count")
  
  func()
  
  local end_time = os.clock()
  local end_memory = collectgarbage("count")
  
  local elapsed = (end_time - start_time) * 1000
  local memory_used = end_memory - start_memory
  
  print(string.format("  %s:", name))
  print(string.format("    Time: %.3f ms", elapsed))
  print(string.format("    Memory: %.2f KB", memory_used))
  print(string.format("    Ops/sec: %.0f", iterations / (elapsed / 1000)))
  
  return elapsed, memory_used
end

local function runBenchmarks()
  print("\n=== Performance Benchmarks ===\n")
  
  local iterations = 10000
  
  print(string.format("Running %d iterations...\n", iterations))
  
  -- Benchmark 1: Without pooling
  print("1. WITHOUT Object Pooling")
  print(string.rep("-", 50))
  
  benchmark("Create & destroy objects", iterations, function()
    local objects = {}
    
    for i = 1, iterations do
      local obj = {
        x = math.random(100),
        y = math.random(100),
        vx = math.random(-10, 10),
        vy = math.random(-10, 10),
        life = math.random(100)
      }
      table.insert(objects, obj)
    end
    
    -- Simulate destruction
    for i = #objects, 1, -1 do
      objects[i] = nil
    end
  end)
  
  print()
  
  -- Benchmark 2: With pooling
  print("2. WITH Object Pooling")
  print(string.rep("-", 50))
  
  local pool_time, pool_memory = benchmark("Pooled objects", iterations, function()
    local pool = ParticlePool:new(100)
    local active = {}
    
    for i = 1, iterations do
      local obj = pool:acquire()
      obj.x = math.random(100)
      obj.y = math.random(100)
      obj.vx = math.random(-10, 10)
      obj.vy = math.random(-10, 10)
      obj.life = math.random(100)
      table.insert(active, obj)
      
      -- Release some objects periodically
      if #active > 50 then
        for j = 1, 10 do
          pool:release(table.remove(active, 1))
        end
      end
    end
    
    -- Release all
    pool:releaseAll()
    
    print()
    pool:printStats()
  end)
  
  print()
  
  -- Benchmark 3: Table reuse comparison
  print("3. Table Creation vs Reuse")
  print(string.rep("-", 50))
  
  local create_time = benchmark("New tables", iterations, function()
    for i = 1, iterations do
      local t = {a = 1, b = 2, c = 3}
      t = nil
    end
  end)
  
  print()
  
  local pool = TablePool:new(10)
  local reuse_time = benchmark("Pooled tables", iterations, function()
    for i = 1, iterations do
      local t = pool:acquire()
      t.a = 1
      t.b = 2
      t.c = 3
      pool:release(t)
    end
  end)
  
  print()
  print(string.format("Speedup: %.2fx faster with pooling", create_time / reuse_time))
  print()
  
  -- Benchmark 4: Pool size impact
  print("4. Pool Size Impact")
  print(string.rep("-", 50))
  
  local pool_sizes = {1, 10, 50, 100, 500}
  local ops = 1000
  
  for _, size in ipairs(pool_sizes) do
    local pool = ParticlePool:new(size)
    
    local time = benchmark(string.format("Pool size %d", size), ops, function()
      for i = 1, ops do
        local obj = pool:acquire()
        pool:release(obj)
      end
    end)
  end
  
  print()
end

-- ============================================================================
-- PRACTICAL EXAMPLES
-- ============================================================================

local function particleSystemExample()
  print("\n=== Particle System Example ===\n")
  
  local pool = ParticlePool:new(50)
  local particles = {}
  
  print("Simulating particle system with pooling...")
  print()
  
  -- Simulate 100 frames
  for frame = 1, 100 do
    -- Spawn new particles
    if frame % 5 == 0 then
      for i = 1, 3 do
        local p = pool:acquire()
        p.x = 0
        p.y = 0
        p.vx = math.random(-10, 10)
        p.vy = math.random(-10, 10)
        p.life = 20
        table.insert(particles, p)
      end
    end
    
    -- Update particles
    for i = #particles, 1, -1 do
      local p = particles[i]
      p.x = p.x + p.vx
      p.y = p.y + p.vy
      p.life = p.life - 1
      
      -- Remove dead particles
      if p.life <= 0 then
        pool:release(p)
        table.remove(particles, i)
      end
    end
  end
  
  print(string.format("Final active particles: %d", #particles))
  print()
  pool:printStats()
  
  -- Cleanup
  for _, p in ipairs(particles) do
    pool:release(p)
  end
end

local function bulletPoolExample()
  print("\n=== Bullet Pool Example (Game) ===\n")
  
  -- Bullet factory
  local bullet_factory = function()
    return {
      x = 0,
      y = 0,
      vx = 0,
      vy = 0,
      damage = 0,
      active = false
    }
  end
  
  local bullet_reset = function(bullet)
    bullet.x = 0
    bullet.y = 0
    bullet.vx = 0
    bullet.vy = 0
    bullet.damage = 0
    bullet.active = false
  end
  
  local bullet_pool = ObjectPool:new(bullet_factory, bullet_reset, 20)
  local active_bullets = {}
  
  print("Simulating shooting game...")
  print()
  
  -- Simulate shooting
  for shot = 1, 50 do
    -- Fire bullet
    local bullet = bullet_pool:acquire()
    bullet.x = 0
    bullet.y = 0
    bullet.vx = 10
    bullet.vy = 0
    bullet.damage = 25
    bullet.active = true
    table.insert(active_bullets, bullet)
    
    -- Update bullets (some go off screen)
    for i = #active_bullets, 1, -1 do
      local b = active_bullets[i]
      b.x = b.x + b.vx
      
      if b.x > 100 then
        bullet_pool:release(b)
        table.remove(active_bullets, i)
      end
    end
  end
  
  print(string.format("Active bullets: %d", #active_bullets))
  print()
  bullet_pool:printStats()
  
  -- Cleanup
  for _, b in ipairs(active_bullets) do
    bullet_pool:release(b)
  end
end

-- ============================================================================
-- DEMO
-- ============================================================================

local function runDemo()
  print("=== Object Pool Pattern Demo ===")
  print("Memory-efficient object reuse for better performance\n")
  
  -- Basic usage
  print("1. Basic Usage")
  print(string.rep("-", 50))
  
  local pool = Vector2DPool:new(5)
  
  print("Initial state:")
  pool:printStats()
  
  print("\nAcquiring 3 vectors:")
  local v1 = pool:acquire()
  local v2 = pool:acquire()
  local v3 = pool:acquire()
  
  v1.x, v1.y = 10, 20
  v2.x, v2.y = 30, 40
  v3.x, v3.y = 50, 60
  
  print(string.format("v1: (%d, %d)", v1.x, v1.y))
  print(string.format("v2: (%d, %d)", v2.x, v2.y))
  print(string.format("v3: (%d, %d)", v3.x, v3.y))
  
  print("\nAfter acquisition:")
  pool:printStats()
  
  print("\nReleasing v2:")
  pool:release(v2)
  pool:printStats()
  
  print("\nAcquiring new vector (should reuse v2):")
  local v4 = pool:acquire()
  v4.x, v4.y = 70, 80
  print(string.format("v4: (%d, %d)", v4.x, v4.y))
  pool:printStats()
  
  -- Run examples
  particleSystemExample()
  bulletPoolExample()
  
  -- Run benchmarks
  runBenchmarks()
end

-- ============================================================================
-- MAIN
-- ============================================================================

local function main()
  local command = arg[1]
  
  if command == "bench" then
    runBenchmarks()
  elseif command == "particle" then
    particleSystemExample()
  elseif command == "bullet" then
    bulletPoolExample()
  else
    runDemo()
  end
  
  print("\n=== Demo Complete ===")
  print("\nKey Benefits of Object Pooling:")
  print("  • Reduced garbage collection pressure")
  print("  • Improved performance for frequent allocations")
  print("  • Predictable memory usage")
  print("  • Lower latency spikes")
  print("\nBest for:")
  print("  • Game objects (bullets, particles, enemies)")
  print("  • Request/response objects in servers")
  print("  • Temporary data structures")
  print("  • Any high-frequency object creation scenario")
end

main()
