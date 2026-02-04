#!/usr/bin/env lua

local socket = require("socket")
local json = require("dkjson")

-- Chat state
local rooms = {}
local clients = {}
local nextClientId = 1

-- Room management
function createRoom(name)
  if not rooms[name] then
    rooms[name] = {
      name = name,
      users = {},
      messages = {}
    }
    print("✓ Created room: " .. name)
  end
end

function joinRoom(roomName, clientId, username)
  if not rooms[roomName] then
    createRoom(roomName)
  end
  
  rooms[roomName].users[clientId] = username
  clients[clientId].room = roomName
  
  local msg = {
    type = "join",
    user = username,
    room = roomName,
    timestamp = os.time()
  }
  
  broadcastToRoom(roomName, msg)
  return true
end

function leaveRoom(roomName, clientId)
  if rooms[roomName] and rooms[roomName].users[clientId] then
    local username = rooms[roomName].users[clientId]
    rooms[roomName].users[clientId] = nil
    
    local msg = {
      type = "leave",
      user = username,
      room = roomName,
      timestamp = os.time()
    }
    
    broadcastToRoom(roomName, msg)
  end
end

function sendMessage(roomName, clientId, content)
  if not rooms[roomName] then return false end
  
  local username = rooms[roomName].users[clientId] or "Anonymous"
  
  local msg = {
    type = "message",
    user = username,
    content = content,
    room = roomName,
    timestamp = os.time()
  }
  
  table.insert(rooms[roomName].messages, msg)
  broadcastToRoom(roomName, msg)
  return true
end

function broadcastToRoom(roomName, message)
  if not rooms[roomName] then return end
  
  local jsonMsg = json.encode(message)
  
  for clientId, username in pairs(rooms[roomName].users) do
    if clients[clientId] and clients[clientId].socket then
      pcall(function()
        clients[clientId].socket:send(jsonMsg .. "\n")
      end)
    end
  end
end

-- HTTP/WebSocket-like server
function handleClient(client, clientId)
  client:settimeout(30)
  
  while true do
    local line, err = client:receive()
    if not line then
      break
    end
    
    local success, data = pcall(json.decode, line)
    if success and data then
      if data.type == "join" then
        joinRoom(data.room or "general", clientId, data.username or "User" .. clientId)
      elseif data.type == "message" then
        sendMessage(data.room or "general", clientId, data.content)
      elseif data.type == "leave" then
        leaveRoom(data.room or "general", clientId)
      end
    end
  end
  
  -- Cleanup
  if clients[clientId] then
    if clients[clientId].room then
      leaveRoom(clients[clientId].room, clientId)
    end
    clients[clientId] = nil
  end
  
  client:close()
end

function runChatServer(port)
  createRoom("general")
  createRoom("random")
  
  local server = socket.bind("*", port)
  server:settimeout(0)
  
  print(string.format("💬 Lua Chat Application running on port %d", port))
  print("Connect with: telnet localhost " .. port)
  
  while true do
    local client = server:accept()
    if client then
      local clientId = nextClientId
      nextClientId = nextClientId + 1
      
      clients[clientId] = {
        socket = client,
        room = nil
      }
      
      client:send(json.encode({
        type = "welcome",
        message = "Welcome to Lua Chat!",
        clientId = clientId
      }) .. "\n")
      
      -- Handle in coroutine
      coroutine.wrap(function()
        handleClient(client, clientId)
      end)()
    end
    
    socket.sleep(0.01)
  end
end

-- Start server
runChatServer(4001)
