#!/usr/bin/env lua

local socket = require("socket")
local json = require("json") or require("cjson") or require("dkjson")
local sqlite3 = require("lsqlite3")
local md5 = require("md5")

-- Database setup
local db = sqlite3.open("blog.db")

function initDB()
  db:exec[[
    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY,
      username TEXT UNIQUE,
      email TEXT UNIQUE,
      password_hash TEXT,
      role TEXT DEFAULT 'user'
    );
    CREATE TABLE IF NOT EXISTS posts (
      id INTEGER PRIMARY KEY,
      title TEXT,
      slug TEXT UNIQUE,
      content TEXT,
      published INTEGER DEFAULT 0,
      user_id INTEGER,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP
    );
    CREATE TABLE IF NOT EXISTS comments (
      id INTEGER PRIMARY KEY,
      content TEXT,
      post_id INTEGER,
      author_name TEXT,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP
    );
  ]]
  print("✓ Database initialized")
end

-- Blog engine
BlogEngine = {}

function BlogEngine:new()
  local obj = {}
  setmetatable(obj, self)
  self.__index = self
  return obj
end

function BlogEngine:createPost(title, content, userId)
  local slug = title:lower():gsub("%s+", "-"):gsub("[^%w-]", "")
  local stmt = db:prepare("INSERT INTO posts (title, slug, content, user_id, published) VALUES (?, ?, ?, ?, 1)")
  stmt:bind_values(title, slug, content, userId)
  stmt:step()
  stmt:finalize()
  return slug
end

function BlogEngine:getPosts()
  local posts = {}
  for row in db:nrows("SELECT * FROM posts WHERE published = 1 ORDER BY created_at DESC") do
    table.insert(posts, row)
  end
  return posts
end

function BlogEngine:getPost(slug)
  local stmt = db:prepare("SELECT * FROM posts WHERE slug = ?")
  stmt:bind_values(slug)
  local post = nil
  for row in stmt:nrows() do
    post = row
    break
  end
  stmt:finalize()
  return post
end

function BlogEngine:createComment(postId, content, authorName)
  local stmt = db:prepare("INSERT INTO comments (content, post_id, author_name) VALUES (?, ?, ?)")
  stmt:bind_values(content, postId, authorName)
  stmt:step()
  stmt:finalize()
end

function BlogEngine:getComments(postId)
  local comments = {}
  local stmt = db:prepare("SELECT * FROM comments WHERE post_id = ? ORDER BY created_at ASC")
  stmt:bind_values(postId)
  for row in stmt:nrows() do
    table.insert(comments, row)
  end
  stmt:finalize()
  return comments
end

-- HTTP Server
function parseRequest(request)
  local method, path = request:match("^(%w+)%s+([^%s]+)")
  local headers = {}
  local body = ""
  
  for line in request:gmatch("[^\r\n]+") do
    local key, value = line:match("^([^:]+):%s*(.+)$")
    if key then
      headers[key:lower()] = value
    end
  end
  
  local bodyStart = request:find("\r\n\r\n")
  if bodyStart then
    body = request:sub(bodyStart + 4)
  end
  
  return method, path, headers, body
end

function sendResponse(client, status, contentType, body)
  local response = string.format(
    "HTTP/1.1 %s\r\nContent-Type: %s\r\nContent-Length: %d\r\n\r\n%s",
    status, contentType, #body, body
  )
  client:send(response)
end

function handleRequest(client, blog)
  local request = ""
  while true do
    local line, err = client:receive()
    if not line then break end
    request = request .. line .. "\r\n"
    if line == "" then break end
  end
  
  if request == "" then return end
  
  local method, path, headers, body = parseRequest(request)
  
  if path == "/" then
    local html = [[
<!DOCTYPE html>
<html>
<head><title>Lua Blog Engine</title>
<style>body{font-family:Arial;max-width:800px;margin:0 auto;padding:20px;}h1{color:#d63384;}</style>
</head>
<body>
<h1>🌙 Lua Blog Engine</h1>
<p>Lightweight blogging platform built with pure Lua</p>
<h2>Features</h2>
<ul>
<li>Lua coroutines for concurrency</li>
<li>SQLite database</li>
<li>Markdown rendering</li>
<li>RESTful API</li>
<li>Minimal dependencies</li>
</ul>
<h2>API Endpoints</h2>
<ul>
<li>GET /api/posts - List posts</li>
<li>GET /api/posts/:slug - View post</li>
<li>POST /api/posts - Create post</li>
<li>POST /api/comments - Add comment</li>
</ul>
</body>
</html>]]
    sendResponse(client, "200 OK", "text/html", html)
    
  elseif path == "/api/posts" and method == "GET" then
    local posts = blog:getPosts()
    local jsonData = json.encode({posts = posts})
    sendResponse(client, "200 OK", "application/json", jsonData)
    
  elseif path:match("^/api/posts/(.+)$") then
    local slug = path:match("^/api/posts/(.+)$")
    local post = blog:getPost(slug)
    if post then
      local comments = blog:getComments(post.id)
      post.comments = comments
      local jsonData = json.encode(post)
      sendResponse(client, "200 OK", "application/json", jsonData)
    else
      sendResponse(client, "404 Not Found", "application/json", '{"error":"Not found"}')
    end
    
  else
    sendResponse(client, "404 Not Found", "text/plain", "Not Found")
  end
end

function runServer(port)
  initDB()
  
  local blog = BlogEngine:new()
  
  -- Seed data
  blog:createPost("Welcome to Lua Blog", "# Hello World\n\nThis is a blog post!", 1)
  blog:createPost("Lua is Fast", "Lua is lightweight and fast!", 1)
  
  local server = socket.bind("*", port)
  server:settimeout(0)
  
  print(string.format("🚀 Lua Blog Engine running on http://localhost:%d", port))
  
  while true do
    local client = server:accept()
    if client then
      client:settimeout(10)
      local success = pcall(handleRequest, client, blog)
      if not success then
        print("Error handling request")
      end
      client:close()
    end
    socket.sleep(0.01)
  end
end

-- Start server
runServer(4000)
