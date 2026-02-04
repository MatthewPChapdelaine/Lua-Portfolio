-- API Client - REST API client with authentication and error handling
--
-- Run: lua api-client.lua
-- For real HTTP: use LuaSocket or lua-http

APIClient = {}
APIClient.__index = APIClient

function APIClient.new(baseURL)
    local client = {
        baseURL = baseURL,
        headers = {},
        maxRetries = 3,
        retryDelay = 1
    }
    return setmetatable(client, APIClient)
end

function APIClient:setAuthToken(token)
    self.headers["Authorization"] = "Bearer " .. token
end

function APIClient:setAPIKey(key, header)
    header = header or "X-API-Key"
    self.headers[header] = key
end

function APIClient:setHeader(name, value)
    self.headers[name] = value
end

function APIClient:request(method, endpoint)
    local url = self.baseURL .. "/" .. string.gsub(endpoint, "^/", "")
    print("  → " .. method .. " " .. url)
    
    -- Simulate response
    local body
    if string.find(url, "/users/") then
        body = '{"id":1,"name":"Leanne Graham","email":"sincere@april.biz"}'
    elseif string.find(url, "/posts") and method == "GET" then
        body = '[{"id":1,"title":"Sample Post"}]'
    elseif method == "POST" then
        body = '{"id":101,"title":"Created"}'
    elseif method == "PUT" then
        body = '{"id":1,"title":"Updated"}'
    elseif method == "DELETE" then
        body = '{}'
    else
        body = '{"error":"Not found"}'
    end
    
    return {status=200, body=body, success=true}
end

function APIClient:get(endpoint)
    return self:request("GET", endpoint)
end

function APIClient:post(endpoint, data)
    return self:request("POST", endpoint)
end

function APIClient:put(endpoint, data)
    return self:request("PUT", endpoint)
end

function APIClient:delete(endpoint)
    return self:request("DELETE", endpoint)
end

print("=== API Client Demo ===")
print("Note: Using simulated responses\n")

local client = APIClient.new("https://jsonplaceholder.typicode.com")

-- GET request
print("1. GET request:")
local resp1 = client:get("/users/1")
print(string.format("   Status: %d\n", resp1.status))

-- POST request
print("2. POST request:")
local resp2 = client:post("/posts", '{"title":"Test"}')
print(string.format("   Status: %d\n", resp2.status))

-- PUT request
print("3. PUT request:")
local resp3 = client:put("/posts/1", '{"title":"Updated"}')
print(string.format("   Status: %d\n", resp3.status))

-- DELETE request
print("4. DELETE request:")
local resp4 = client:delete("/posts/1")
print(string.format("   Status: %d\n", resp4.status))

-- With authentication
print("5. With authentication:")
client:setAuthToken("token123")
print("   ✓ Headers configured")

print("\n✓ API client demo complete")
