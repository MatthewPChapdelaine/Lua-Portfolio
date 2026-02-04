#!/usr/bin/env lua
--[[
  web_framework.lua
  
  Mini HTTP Framework with Routing and Middleware
  
  Features:
  - Express-like routing (GET, POST, PUT, DELETE)
  - Middleware chain
  - URL parameter extraction
  - Query string parsing
  - JSON response helpers
  - Static file serving
  
  Requirements:
  - LuaSocket (optional, includes mock)
  
  Usage:
    lua web_framework.lua
  
  Example:
    GET  http://localhost:8080/
    GET  http://localhost:8080/users/123
    POST http://localhost:8080/api/data
--]]

-- Try to load LuaSocket
local socket_available, socket = pcall(require, "socket")

if not socket_available then
  print("Warning: LuaSocket not found. Using mock implementation.")
  socket = {
    bind = function() return {
      listen = function() end,
      accept = function() return nil end,
      settimeout = function() end,
      close = function() end
    } end,
    sleep = function() end
  }
end

-- ============================================================================
-- HTTP REQUEST PARSER
-- ============================================================================

local Request = {}
Request.__index = Request

function Request:new(raw_request)
  local self = setmetatable({}, Request)
  
  if not raw_request or raw_request == "" then
    return self
  end
  
  -- Parse request line
  local request_line = raw_request:match("^([^\r\n]+)")
  if request_line then
    self.method, self.path, self.version = request_line:match("^(%w+)%s+([^%s]+)%s+(HTTP/%d+%.%d+)")
  end
  
  -- Parse path and query string
  if self.path then
    local path, query = self.path:match("^([^?]+)%??(.*)$")
    self.path = path or self.path
    self.query = {}
    
    if query and query ~= "" then
      for key, value in query:gmatch("([^&=]+)=([^&=]+)") do
        self.query[key] = value
      end
    end
  end
  
  -- Parse headers
  self.headers = {}
  for line in raw_request:gmatch("\r?\n([^\r\n]+)") do
    if line == "" then break end
    local key, value = line:match("^([^:]+):%s*(.+)$")
    if key then
      self.headers[key:lower()] = value
    end
  end
  
  -- Parse body
  local body_start = raw_request:find("\r?\n\r?\n")
  if body_start then
    self.body = raw_request:sub(body_start + 2)
  end
  
  self.params = {}
  
  return self
end

-- ============================================================================
-- HTTP RESPONSE BUILDER
-- ============================================================================

local Response = {}
Response.__index = Response

function Response:new()
  local self = setmetatable({}, Response)
  self.status = 200
  self.headers = {
    ["Content-Type"] = "text/html; charset=utf-8",
    ["Server"] = "LuaFramework/1.0"
  }
  self.body = ""
  return self
end

function Response:status_code(code)
  self.status = code
  return self
end

function Response:header(key, value)
  self.headers[key] = value
  return self
end

function Response:send(body)
  self.body = tostring(body)
  return self
end

function Response:json(data)
  self:header("Content-Type", "application/json")
  self.body = self:encodeJSON(data)
  return self
end

function Response:encodeJSON(data)
  local function encode_value(val)
    local t = type(val)
    if t == "string" then
      return '"' .. val:gsub('"', '\\"') .. '"'
    elseif t == "number" or t == "boolean" then
      return tostring(val)
    elseif t == "table" then
      local is_array = #val > 0
      local parts = {}
      
      if is_array then
        for i, v in ipairs(val) do
          table.insert(parts, encode_value(v))
        end
        return "[" .. table.concat(parts, ",") .. "]"
      else
        for k, v in pairs(val) do
          table.insert(parts, '"' .. tostring(k) .. '":' .. encode_value(v))
        end
        return "{" .. table.concat(parts, ",") .. "}"
      end
    elseif t == "nil" then
      return "null"
    else
      return '"' .. tostring(val) .. '"'
    end
  end
  
  return encode_value(data)
end

function Response:render()
  local status_messages = {
    [200] = "OK",
    [201] = "Created",
    [204] = "No Content",
    [400] = "Bad Request",
    [404] = "Not Found",
    [500] = "Internal Server Error"
  }
  
  local status_text = status_messages[self.status] or "Unknown"
  local lines = {string.format("HTTP/1.1 %d %s", self.status, status_text)}
  
  self.headers["Content-Length"] = #self.body
  
  for key, value in pairs(self.headers) do
    table.insert(lines, string.format("%s: %s", key, value))
  end
  
  table.insert(lines, "")
  table.insert(lines, self.body)
  
  return table.concat(lines, "\r\n")
end

-- ============================================================================
-- ROUTER
-- ============================================================================

local Router = {}
Router.__index = Router

function Router:new()
  local self = setmetatable({}, Router)
  self.routes = {}
  self.middleware = {}
  return self
end

function Router:use(middleware)
  table.insert(self.middleware, middleware)
end

function Router:addRoute(method, pattern, handler)
  table.insert(self.routes, {
    method = method,
    pattern = pattern,
    handler = handler
  })
end

function Router:get(pattern, handler)
  self:addRoute("GET", pattern, handler)
end

function Router:post(pattern, handler)
  self:addRoute("POST", pattern, handler)
end

function Router:put(pattern, handler)
  self:addRoute("PUT", pattern, handler)
end

function Router:delete(pattern, handler)
  self:addRoute("DELETE", pattern, handler)
end

-- Convert route pattern to Lua pattern and extract param names
function Router:compilePattern(pattern)
  local param_names = {}
  
  -- Extract parameter names
  for param in pattern:gmatch(":([%w_]+)") do
    table.insert(param_names, param)
  end
  
  -- Convert to Lua pattern
  local lua_pattern = pattern:gsub(":[%w_]+", "([^/]+)")
  lua_pattern = "^" .. lua_pattern .. "$"
  
  return lua_pattern, param_names
end

function Router:matchRoute(request)
  for _, route in ipairs(self.routes) do
    if route.method == request.method then
      local lua_pattern, param_names = self:compilePattern(route.pattern)
      local matches = {request.path:match(lua_pattern)}
      
      if #matches > 0 then
        -- Extract parameters
        for i, name in ipairs(param_names) do
          request.params[name] = matches[i]
        end
        
        return route.handler
      end
    end
  end
  
  return nil
end

function Router:handle(request, response)
  -- Execute middleware chain
  local function executeMiddleware(index)
    if index > #self.middleware then
      -- All middleware done, execute handler
      local handler = self:matchRoute(request)
      
      if handler then
        handler(request, response)
      else
        response:status_code(404):send([[
          <!DOCTYPE html>
          <html><body>
          <h1>404 Not Found</h1>
          <p>The requested resource was not found.</p>
          </body></html>
        ]])
      end
      
      return
    end
    
    local middleware = self.middleware[index]
    
    -- Create next function
    local function next()
      executeMiddleware(index + 1)
    end
    
    middleware(request, response, next)
  end
  
  executeMiddleware(1)
end

-- ============================================================================
-- APPLICATION
-- ============================================================================

local App = {}
App.__index = App

function App:new()
  local self = setmetatable({}, App)
  self.router = Router:new()
  return self
end

function App:use(middleware)
  self.router:use(middleware)
  return self
end

function App:get(pattern, handler)
  self.router:get(pattern, handler)
  return self
end

function App:post(pattern, handler)
  self.router:post(pattern, handler)
  return self
end

function App:put(pattern, handler)
  self.router:put(pattern, handler)
  return self
end

function App:delete(pattern, handler)
  self.router:delete(pattern, handler)
  return self
end

function App:listen(port)
  if not socket_available then
    print("\n=== Demo Mode ===")
    self:runDemo()
    return
  end
  
  local server = socket.bind("*", port)
  if not server then
    error("Could not bind to port " .. port)
  end
  
  server:settimeout(0.1)
  print(string.format("Server listening on http://localhost:%d", port))
  print("Press Ctrl+C to stop\n")
  
  while true do
    local client = server:accept()
    
    if client then
      client:settimeout(5)
      local raw_request = ""
      
      while true do
        local line, err = client:receive()
        if not line then break end
        raw_request = raw_request .. line .. "\n"
        if line == "" then break end
      end
      
      local request = Request:new(raw_request)
      local response = Response:new()
      
      if request.method then
        print(string.format("%s %s", request.method, request.path))
        self.router:handle(request, response)
      end
      
      client:send(response:render())
      client:close()
    end
  end
end

function App:runDemo()
  print("\nSimulating HTTP requests:\n")
  
  local test_cases = {
    {method = "GET", path = "/"},
    {method = "GET", path = "/users/42"},
    {method = "GET", path = "/api/data?limit=10&offset=20"},
    {method = "POST", path = "/api/submit"},
    {method = "GET", path = "/nonexistent"}
  }
  
  for i, test in ipairs(test_cases) do
    local raw_request = string.format("%s %s HTTP/1.1\r\n\r\n", test.method, test.path)
    local request = Request:new(raw_request)
    local response = Response:new()
    
    print(string.format("Request %d: %s %s", i, test.method, test.path))
    self.router:handle(request, response)
    print(string.format("Response: %d\n", response.status))
  end
  
  print("\nTo run real server, install LuaSocket:")
  print("  luarocks install luasocket")
end

-- ============================================================================
-- DEMO APPLICATION
-- ============================================================================

local app = App:new()

-- Middleware: Logger
app:use(function(req, res, next)
  local start_time = os.clock()
  next()
  local elapsed = (os.clock() - start_time) * 1000
  print(string.format("  [%.2fms] %s %s -> %d", elapsed, req.method or "?", req.path or "?", res.status))
end)

-- Middleware: Add custom header
app:use(function(req, res, next)
  res:header("X-Powered-By", "Lua Web Framework")
  next()
end)

-- Routes
app:get("/", function(req, res)
  res:send([[
    <!DOCTYPE html>
    <html>
    <head><title>Lua Web Framework</title></head>
    <body>
      <h1>Welcome to Lua Web Framework!</h1>
      <p>Try these routes:</p>
      <ul>
        <li><a href="/">/</a> - Home</li>
        <li><a href="/users/123">/users/:id</a> - User by ID</li>
        <li><a href="/api/data">/api/data</a> - JSON API</li>
        <li><a href="/api/data?limit=5&offset=10">/api/data?params</a> - With query params</li>
      </ul>
    </body>
    </html>
  ]])
end)

app:get("/users/:id", function(req, res)
  res:json({
    user_id = req.params.id,
    name = "John Doe",
    email = "john@example.com"
  })
end)

app:get("/api/data", function(req, res)
  local limit = req.query.limit or "10"
  local offset = req.query.offset or "0"
  
  res:json({
    data = {
      {id = 1, name = "Item 1"},
      {id = 2, name = "Item 2"},
      {id = 3, name = "Item 3"}
    },
    pagination = {
      limit = tonumber(limit),
      offset = tonumber(offset),
      total = 100
    }
  })
end)

app:post("/api/submit", function(req, res)
  res:status_code(201):json({
    success = true,
    message = "Data received",
    received_body = req.body
  })
end)

-- Start server
app:listen(8080)
