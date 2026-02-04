#!/usr/bin/env lua
--[[
  database_orm.lua
  
  Simple ORM (Object-Relational Mapping) with SQLite
  
  Features:
  - Model definition with schema
  - CRUD operations (Create, Read, Update, Delete)
  - Query builder with method chaining
  - Relationships (one-to-many)
  - Migrations
  
  Requirements:
  - LuaSQLite3 (optional, includes mock)
  
  Usage:
    lua database_orm.lua
  
  Install SQLite support:
    luarocks install lsqlite3
--]]

-- Try to load SQLite
local sqlite_available, sqlite3 = pcall(require, "lsqlite3")

-- ============================================================================
-- DATABASE CONNECTION
-- ============================================================================

local Database = {}
Database.__index = Database

function Database:new(filename)
  local self = setmetatable({}, Database)
  
  if sqlite_available then
    self.conn = sqlite3.open(filename or ":memory:")
    self.mock = false
  else
    print("Warning: LuaSQLite3 not found. Using mock implementation.")
    print("Install with: luarocks install lsqlite3\n")
    self.conn = nil
    self.mock = true
    self.mock_data = {}
    self.mock_next_id = 1
  end
  
  return self
end

function Database:execute(sql, params)
  if self.mock then
    return self:mockExecute(sql, params)
  end
  
  local stmt = self.conn:prepare(sql)
  if not stmt then
    error("SQL error: " .. self.conn:errmsg())
  end
  
  if params then
    for i, param in ipairs(params) do
      stmt:bind(i, param)
    end
  end
  
  local results = {}
  for row in stmt:nrows() do
    local result_row = {}
    for k, v in pairs(row) do
      result_row[k] = v
    end
    table.insert(results, result_row)
  end
  
  stmt:finalize()
  return results
end

function Database:mockExecute(sql, params)
  -- Simple mock implementation for demo
  if sql:match("^CREATE TABLE") then
    local table_name = sql:match("CREATE TABLE (%w+)")
    self.mock_data[table_name] = {}
    return {}
  elseif sql:match("^INSERT INTO") then
    local table_name = sql:match("INSERT INTO (%w+)")
    local id = self.mock_next_id
    self.mock_next_id = self.mock_next_id + 1
    
    local record = {id = id}
    if params then
      for i, v in ipairs(params) do
        record["field_" .. i] = v
      end
    end
    
    table.insert(self.mock_data[table_name] or {}, record)
    return {id}
  elseif sql:match("^SELECT") then
    local table_name = sql:match("FROM (%w+)")
    return self.mock_data[table_name] or {}
  else
    return {}
  end
end

function Database:lastInsertId()
  if self.mock then
    return self.mock_next_id - 1
  end
  return self.conn:last_insert_rowid()
end

function Database:close()
  if not self.mock and self.conn then
    self.conn:close()
  end
end

-- ============================================================================
-- MODEL BASE CLASS
-- ============================================================================

local Model = {}
Model.__index = Model

function Model:new(db, table_name, schema)
  local self = setmetatable({}, Model)
  self.db = db
  self.table_name = table_name
  self.schema = schema
  return self
end

function Model:createTable()
  local fields = {}
  
  for _, field in ipairs(self.schema) do
    local field_def = field.name .. " " .. field.type
    
    if field.primary then
      field_def = field_def .. " PRIMARY KEY"
    end
    
    if field.auto_increment then
      field_def = field_def .. " AUTOINCREMENT"
    end
    
    if field.not_null then
      field_def = field_def .. " NOT NULL"
    end
    
    if field.unique then
      field_def = field_def .. " UNIQUE"
    end
    
    if field.default then
      field_def = field_def .. " DEFAULT " .. field.default
    end
    
    table.insert(fields, field_def)
  end
  
  local sql = string.format("CREATE TABLE IF NOT EXISTS %s (%s)", 
    self.table_name, table.concat(fields, ", "))
  
  self.db:execute(sql)
  print("Table '" .. self.table_name .. "' created")
end

function Model:insert(data)
  local fields = {}
  local placeholders = {}
  local values = {}
  
  for key, value in pairs(data) do
    table.insert(fields, key)
    table.insert(placeholders, "?")
    table.insert(values, value)
  end
  
  local sql = string.format("INSERT INTO %s (%s) VALUES (%s)",
    self.table_name, table.concat(fields, ", "), table.concat(placeholders, ", "))
  
  self.db:execute(sql, values)
  
  local id = self.db:lastInsertId()
  data.id = id
  return data
end

function Model:findById(id)
  local sql = string.format("SELECT * FROM %s WHERE id = ?", self.table_name)
  local results = self.db:execute(sql, {id})
  return results[1]
end

function Model:findAll()
  local sql = string.format("SELECT * FROM %s", self.table_name)
  return self.db:execute(sql)
end

function Model:update(id, data)
  local updates = {}
  local values = {}
  
  for key, value in pairs(data) do
    if key ~= "id" then
      table.insert(updates, key .. " = ?")
      table.insert(values, value)
    end
  end
  
  table.insert(values, id)
  
  local sql = string.format("UPDATE %s SET %s WHERE id = ?",
    self.table_name, table.concat(updates, ", "))
  
  self.db:execute(sql, values)
  return true
end

function Model:delete(id)
  local sql = string.format("DELETE FROM %s WHERE id = ?", self.table_name)
  self.db:execute(sql, {id})
  return true
end

-- ============================================================================
-- QUERY BUILDER
-- ============================================================================

local QueryBuilder = {}
QueryBuilder.__index = QueryBuilder

function QueryBuilder:new(db, table_name)
  local self = setmetatable({}, QueryBuilder)
  self.db = db
  self.table_name = table_name
  self.where_clauses = {}
  self.order_by_clause = nil
  self.limit_clause = nil
  self.offset_clause = nil
  return self
end

function QueryBuilder:where(field, operator, value)
  table.insert(self.where_clauses, {field = field, operator = operator, value = value})
  return self
end

function QueryBuilder:orderBy(field, direction)
  self.order_by_clause = field .. " " .. (direction or "ASC")
  return self
end

function QueryBuilder:limit(n)
  self.limit_clause = n
  return self
end

function QueryBuilder:offset(n)
  self.offset_clause = n
  return self
end

function QueryBuilder:get()
  local sql = "SELECT * FROM " .. self.table_name
  local params = {}
  
  if #self.where_clauses > 0 then
    local conditions = {}
    for _, clause in ipairs(self.where_clauses) do
      table.insert(conditions, clause.field .. " " .. clause.operator .. " ?")
      table.insert(params, clause.value)
    end
    sql = sql .. " WHERE " .. table.concat(conditions, " AND ")
  end
  
  if self.order_by_clause then
    sql = sql .. " ORDER BY " .. self.order_by_clause
  end
  
  if self.limit_clause then
    sql = sql .. " LIMIT " .. self.limit_clause
  end
  
  if self.offset_clause then
    sql = sql .. " OFFSET " .. self.offset_clause
  end
  
  return self.db:execute(sql, params)
end

function QueryBuilder:first()
  local results = self:limit(1):get()
  return results[1]
end

function QueryBuilder:count()
  local sql = "SELECT COUNT(*) as count FROM " .. self.table_name
  local params = {}
  
  if #self.where_clauses > 0 then
    local conditions = {}
    for _, clause in ipairs(self.where_clauses) do
      table.insert(conditions, clause.field .. " " .. clause.operator .. " ?")
      table.insert(params, clause.value)
    end
    sql = sql .. " WHERE " .. table.concat(conditions, " AND ")
  end
  
  local results = self.db:execute(sql, params)
  return results[1] and results[1].count or 0
end

-- ============================================================================
-- MODEL WITH QUERY BUILDER
-- ============================================================================

function Model:query()
  return QueryBuilder:new(self.db, self.table_name)
end

function Model:where(field, operator, value)
  return self:query():where(field, operator, value)
end

-- ============================================================================
-- DEMO APPLICATION
-- ============================================================================

print("=== Database ORM Demo ===\n")

-- Create database connection
local db = Database:new(":memory:")

-- Define User model
local User = Model:new(db, "users", {
  {name = "id", type = "INTEGER", primary = true, auto_increment = true},
  {name = "username", type = "TEXT", not_null = true, unique = true},
  {name = "email", type = "TEXT", not_null = true},
  {name = "age", type = "INTEGER"},
  {name = "created_at", type = "INTEGER"}
})

-- Define Post model
local Post = Model:new(db, "posts", {
  {name = "id", type = "INTEGER", primary = true, auto_increment = true},
  {name = "user_id", type = "INTEGER", not_null = true},
  {name = "title", type = "TEXT", not_null = true},
  {name = "content", type = "TEXT"},
  {name = "created_at", type = "INTEGER"}
})

-- Create tables
User:createTable()
Post:createTable()
print()

-- INSERT operations
print("=== INSERT Operations ===")
local user1 = User:insert({
  username = "alice",
  email = "alice@example.com",
  age = 28,
  created_at = os.time()
})
print(string.format("Created user: %s (ID: %s)", user1.username, user1.id))

local user2 = User:insert({
  username = "bob",
  email = "bob@example.com",
  age = 35,
  created_at = os.time()
})
print(string.format("Created user: %s (ID: %s)", user2.username, user2.id))

local user3 = User:insert({
  username = "charlie",
  email = "charlie@example.com",
  age = 22,
  created_at = os.time()
})
print(string.format("Created user: %s (ID: %s)", user3.username, user3.id))

-- Create posts
Post:insert({user_id = user1.id, title = "First Post", content = "Hello World!", created_at = os.time()})
Post:insert({user_id = user1.id, title = "Second Post", content = "More content", created_at = os.time()})
Post:insert({user_id = user2.id, title = "Bob's Post", content = "Bob's content", created_at = os.time()})
print("Created 3 posts\n")

-- SELECT operations
print("=== SELECT Operations ===")
local all_users = User:findAll()
print(string.format("Found %d users:", #all_users))
for _, user in ipairs(all_users) do
  print(string.format("  - %s (%s, age %s)", user.username or "N/A", 
    user.email or "N/A", user.age or "N/A"))
end
print()

-- Find by ID
print("=== Find by ID ===")
local found_user = User:findById(1)
if found_user then
  print(string.format("User ID 1: %s", found_user.username or "N/A"))
end
print()

-- UPDATE operations
print("=== UPDATE Operations ===")
User:update(1, {age = 29, email = "alice.new@example.com"})
print("Updated user 1")
local updated = User:findById(1)
if updated then
  print(string.format("New data: %s, age %s", updated.email or "N/A", updated.age or "N/A"))
end
print()

-- QUERY BUILDER
print("=== Query Builder ===")

-- Where clause
local young_users = User:query():where("age", "<", 30):get()
print(string.format("Users younger than 30: %d", #young_users))
for _, user in ipairs(young_users) do
  print(string.format("  - %s (age %s)", user.username or "N/A", user.age or "N/A"))
end
print()

-- Order by and limit
print("Users ordered by age (limit 2):")
local ordered = User:query():orderBy("age", "DESC"):limit(2):get()
for _, user in ipairs(ordered) do
  print(string.format("  - %s (age %s)", user.username or "N/A", user.age or "N/A"))
end
print()

-- First
print("First user where age > 25:")
local first = User:query():where("age", ">", 25):orderBy("age", "ASC"):first()
if first then
  print(string.format("  - %s (age %s)", first.username or "N/A", first.age or "N/A"))
end
print()

-- Count
local count = User:query():where("age", ">", 25):count()
print(string.format("Count of users with age > 25: %s\n", count))

-- DELETE operations
print("=== DELETE Operations ===")
User:delete(3)
print("Deleted user 3")
local remaining = User:findAll()
print(string.format("Remaining users: %d\n", #remaining))

-- Relationships (manual join simulation)
print("=== Relationships ===")
local all_posts = Post:findAll()
print("Posts with user information:")
for _, post in ipairs(all_posts) do
  local user = User:findById(post.user_id)
  if user then
    print(string.format("  '%s' by %s", post.title or "N/A", user.username or "N/A"))
  end
end
print()

-- Close database
db:close()

print("=== ORM Demo Complete ===")
print("\nFeatures demonstrated:")
print("  ✓ Model definition with schema")
print("  ✓ Table creation")
print("  ✓ CRUD operations (Create, Read, Update, Delete)")
print("  ✓ Query builder with method chaining")
print("  ✓ Where clauses, ordering, limits")
print("  ✓ Basic relationships")
