#!/usr/bin/env lua
--[[
  multi_threaded_server.lua
  
  Concurrent TCP Server using LuaSocket with Coroutines
  
  Features:
  - Non-blocking concurrent client handling
  - Coroutine-based lightweight "threading"
  - Echo server and HTTP-like response demo
  - Connection pooling and management
  
  Requirements:
  - LuaSocket (optional, includes fallback mock)
  
  Usage:
    lua multi_threaded_server.lua [port]
  
  Example:
    lua multi_threaded_server.lua 8080
    # In another terminal: telnet localhost 8080
--]]

-- Try to load LuaSocket, use mock if unavailable
local socket_available, socket = pcall(require, "socket")

-- Mock socket implementation for demo purposes
if not socket_available then
  print("Warning: LuaSocket not found. Using mock implementation.")
  print("Install with: luarocks install luasocket")
  socket = {
    bind = function(host, port)
      return {
        listen = function() end,
        accept = function() return nil end,
        settimeout = function() end,
        close = function() end
      }
    end
  }
end

-- Server class using OOP pattern with metatables
local Server = {}
Server.__index = Server

function Server:new(host, port)
  local self = setmetatable({}, Server)
  self.host = host or "*"
  self.port = port or 8080
  self.clients = {}
  self.running = false
  self.handlers = {}
  return self
end

-- Add request handler
function Server:addHandler(pattern, handler)
  table.insert(self.handlers, {pattern = pattern, handler = handler})
end

-- Create client coroutine for concurrent handling
function Server:createClientCoroutine(client)
  return coroutine.create(function()
    local buffer = ""
    local line, err
    
    while true do
      line, err = client:receive()
      
      if not line then
        if err == "closed" then
          print("Client disconnected")
          break
        elseif err == "timeout" then
          coroutine.yield()
        else
          print("Error receiving data: " .. tostring(err))
          break
        end
      else
        buffer = buffer .. line .. "\n"
        
        -- Process complete requests
        if line == "" or line:match("^quit") then
          local response = self:processRequest(buffer)
          client:send(response)
          
          if line:match("^quit") then
            break
          end
          
          buffer = ""
        end
        
        coroutine.yield()
      end
    end
    
    client:close()
  end)
end

-- Process client request through handlers
function Server:processRequest(request)
  for _, handler_info in ipairs(self.handlers) do
    if request:match(handler_info.pattern) then
      return handler_info.handler(request)
    end
  end
  
  return "HTTP/1.1 200 OK\r\n" ..
         "Content-Type: text/plain\r\n" ..
         "Connection: close\r\n\r\n" ..
         "Echo: " .. request
end

-- Main server loop with coroutine scheduling
function Server:start()
  local server_socket, err = socket.bind(self.host, self.port)
  
  if not server_socket then
    error("Could not bind to " .. self.host .. ":" .. self.port .. ": " .. tostring(err))
  end
  
  server_socket:settimeout(0) -- Non-blocking
  print(string.format("Server listening on %s:%d", self.host, self.port))
  print("Press Ctrl+C to stop")
  
  self.running = true
  
  while self.running do
    -- Accept new connections
    local client = server_socket:accept()
    
    if client then
      client:settimeout(0) -- Non-blocking
      local co = self:createClientCoroutine(client)
      table.insert(self.clients, {
        socket = client,
        coroutine = co,
        active = true
      })
      print(string.format("New client connected. Total clients: %d", #self.clients))
    end
    
    -- Process all active client coroutines
    local active_clients = {}
    for _, client_info in ipairs(self.clients) do
      if client_info.active then
        local ok, err = coroutine.resume(client_info.coroutine)
        
        if not ok then
          print("Coroutine error: " .. tostring(err))
          client_info.socket:close()
          client_info.active = false
        elseif coroutine.status(client_info.coroutine) == "dead" then
          client_info.active = false
        else
          table.insert(active_clients, client_info)
        end
      end
    end
    
    self.clients = active_clients
    
    -- Small sleep to prevent CPU spinning
    socket.sleep(0.001)
  end
  
  server_socket:close()
  print("Server stopped")
end

-- Stop server
function Server:stop()
  self.running = false
  for _, client_info in ipairs(self.clients) do
    if client_info.active then
      client_info.socket:close()
    end
  end
end

-- HTTP-like handler
local function httpHandler(request)
  local method, path = request:match("^(%w+)%s+([^%s]+)")
  
  local response_body = string.format([[
<!DOCTYPE html>
<html>
<head><title>Lua Server</title></head>
<body>
<h1>Lua Concurrent Server</h1>
<p>Method: %s</p>
<p>Path: %s</p>
<p>Request:</p>
<pre>%s</pre>
</body>
</html>
]], method or "UNKNOWN", path or "/", request)
  
  return string.format(
    "HTTP/1.1 200 OK\r\n" ..
    "Content-Type: text/html\r\n" ..
    "Content-Length: %d\r\n" ..
    "Connection: close\r\n\r\n%s",
    #response_body, response_body
  )
end

-- Demo mode for testing without network
local function demoMode()
  print("\n=== Demo Mode (LuaSocket not available) ===\n")
  
  -- Demonstrate coroutine-based concurrency
  local function worker(id, tasks)
    return coroutine.create(function()
      for i, task in ipairs(tasks) do
        print(string.format("Worker %d: Processing task %d: %s", id, i, task))
        coroutine.yield()
      end
      print(string.format("Worker %d: Completed all tasks", id))
    end)
  end
  
  -- Create multiple workers
  local workers = {}
  table.insert(workers, worker(1, {"Parse request", "Query database", "Send response"}))
  table.insert(workers, worker(2, {"Validate input", "Process data", "Update cache"}))
  table.insert(workers, worker(3, {"Read file", "Transform data", "Write output"}))
  
  -- Schedule workers round-robin
  print("Simulating concurrent request handling with coroutines:\n")
  local active = true
  while active do
    active = false
    for i, co in ipairs(workers) do
      if coroutine.status(co) ~= "dead" then
        coroutine.resume(co)
        active = true
      end
    end
  end
  
  print("\n=== All workers completed ===")
  print("\nTo run the real server, install LuaSocket:")
  print("  luarocks install luasocket")
  print("Then run: lua multi_threaded_server.lua 8080")
end

-- Main execution
if not socket_available then
  demoMode()
else
  local port = tonumber(arg[1]) or 8080
  local server = Server:new("*", port)
  
  -- Register handlers
  server:addHandler("^GET", httpHandler)
  server:addHandler("^POST", httpHandler)
  
  -- Start server
  local ok, err = pcall(function()
    server:start()
  end)
  
  if not ok then
    print("Server error: " .. tostring(err))
    server:stop()
  end
end
