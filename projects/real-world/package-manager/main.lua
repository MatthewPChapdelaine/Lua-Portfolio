#!/usr/bin/env lua

local json = require("dkjson")

-- Package Manager
PackageManager = {}

function PackageManager:new()
  local obj = {
    registry = {
      luasocket = { version = "3.1.0", deps = {} },
      lsqlite3 = { version = "0.9.5", deps = {} },
      dkjson = { version = "2.6", deps = {} },
      penlight = { version = "1.13.1", deps = {"luasocket"} },
      lapis = { version = "1.8.0", deps = {"luasocket", "dkjson"} }
    },
    installed = {}
  }
  setmetatable(obj, self)
  self.__index = self
  return obj
end

function PackageManager:parseManifest(path)
  local file = io.open(path, "r")
  if not file then
    return nil, "Manifest not found"
  end
  
  local content = file:read("*all")
  file:close()
  
  local manifest = json.decode(content)
  return manifest
end

function PackageManager:resolveDependencies(packages)
  local resolved = {}
  local visited = {}
  
  local function resolve(name, constraint)
    if visited[name] then return end
    visited[name] = true
    
    if self.registry[name] then
      local pkg = self.registry[name]
      table.insert(resolved, {name = name, version = pkg.version})
      
      for _, dep in ipairs(pkg.deps) do
        resolve(dep, "*")
      end
    end
  end
  
  for _, pkg in ipairs(packages) do
    resolve(pkg.name, pkg.constraint or "*")
  end
  
  return resolved
end

function PackageManager:install(packages)
  print("📥 Installing packages...")
  for _, pkg in ipairs(packages) do
    print(string.format("  ⬇  %s @ %s", pkg.name, pkg.version))
    self.installed[pkg.name] = pkg.version
    -- Simulate download
    os.execute("sleep 0.1")
  end
end

function PackageManager:generateLock(packages)
  local lock = {}
  for _, pkg in ipairs(packages) do
    lock[pkg.name] = pkg.version
  end
  
  local file = io.open("package.lock", "w")
  if file then
    file:write(json.encode(lock, {indent = true}))
    file:close()
    print("📝 Generated package.lock")
  end
end

function PackageManager:listInstalled()
  print("\n📦 Installed packages:")
  for name, version in pairs(self.installed) do
    print(string.format("  %s @ %s", name, version))
  end
end

function PackageManager:visualizeGraph(packages)
  print("\n🌳 Dependency Graph:")
  local visited = {}
  
  local function printDeps(name, indent)
    if visited[name] then return end
    visited[name] = true
    
    print(string.format("%s%s", indent, name))
    
    if self.registry[name] then
      for _, dep in ipairs(self.registry[name].deps) do
        printDeps(dep, indent .. "  └─ ")
      end
    end
  end
  
  for _, pkg in ipairs(packages) do
    printDeps(pkg.name, "")
  end
end

-- CLI
function main(args)
  local pm = PackageManager:new()
  
  local command = args[1]
  
  if command == "install" then
    print("📦 Reading package.json...")
    local manifest, err = pm:parseManifest("package.json")
    if not manifest then
      print("❌ Error: " .. err)
      return
    end
    
    print("🔍 Resolving dependencies...")
    local resolved = pm:resolveDependencies(manifest.dependencies or {})
    print(string.format("✓ Resolved %d packages", #resolved))
    
    pm:install(resolved)
    pm:generateLock(resolved)
    print("✓ Installation complete!")
    
  elseif command == "list" then
    pm:listInstalled()
    
  elseif command == "graph" then
    local manifest = pm:parseManifest("package.json")
    if manifest then
      local resolved = pm:resolveDependencies(manifest.dependencies or {})
      pm:visualizeGraph(manifest.dependencies or {})
    end
    
  else
    print([[
PackageManager - Lua Dependency Management

Usage:
  lua main.lua install    Install dependencies
  lua main.lua list       List installed packages
  lua main.lua graph      Show dependency graph
]])
  end
end

-- Run
main(arg)
