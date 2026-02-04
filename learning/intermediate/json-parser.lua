-- JSON Parser - Parse, manipulate, validate and write JSON data
--
-- Run: lua json-parser.lua

-- Simple JSON encoding (for demo - use lua-cjson in production)
function encodeJSON(obj)
    if type(obj) == "table" then
        local items = {}
        for k, v in pairs(obj) do
            if type(k) == "number" then
                table.insert(items, encodeJSON(v))
            else
                table.insert(items, string.format('"%s":%s', k, encodeJSON(v)))
            end
        end
        return "{" .. table.concat(items, ",") .. "}"
    elseif type(obj) == "string" then
        return string.format('"%s"', obj)
    else
        return tostring(obj)
    end
end

-- Sample data
local users = {
    {id=1, name="Alice", email="alice@example.com", age=28},
    {id=2, name="Bob", email="bob@example.com", age=35},
    {id=3, name="Charlie", email="charlie@example.com", age=42}
}

-- Validate email
function validateEmail(email)
    return string.find(email, "@") and string.find(email, "%.")
end

-- Validate user
function validateUser(user)
    if user.id <= 0 then return "Invalid user ID" end
    if not user.name or user.name == "" then return "Name cannot be empty" end
    if not validateEmail(user.email) then return "Invalid email format" end
    if user.age < 0 then return "Invalid age" end
    return nil
end

-- Manipulate data
function manipulateData(users)
    -- Add new user
    table.insert(users, {id=4, name="Diana", email="diana@example.com", age=31})
    
    -- Update existing user
    for _, user in ipairs(users) do
        if user.id == 2 then user.age = 36 end
    end
    
    -- Filter users over 30
    local filtered = {}
    for _, user in ipairs(users) do
        if user.age > 30 then table.insert(filtered, user) end
    end
    
    -- Sort by age
    table.sort(users, function(a, b) return a.age < b.age end)
    
    return users, filtered
end

print("=== JSON Parser Demo ===\n")

-- Validate users
print("Validating users:")
for _, user in ipairs(users) do
    local error = validateUser(user)
    if error then
        print(string.format("  ✗ User %d: %s", user.id, error))
    else
        print(string.format("  ✓ User %d: Valid", user.id))
    end
end
print()

-- Show JSON
print("JSON representation:")
print(encodeJSON(users))
print()

-- Manipulate data
print("Manipulating data...")
local sorted, filtered = manipulateData(users)
print("✓ Data manipulated\n")

-- Show results
print("Users over 30:")
for _, user in ipairs(filtered) do
    print(string.format("  - %s (age: %d)", user.name, user.age))
end

print("\n✓ Demo complete")
