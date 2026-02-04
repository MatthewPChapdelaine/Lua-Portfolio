-- Web Scraper - Make HTTP requests and parse HTML/JSON responses
--
-- Run: lua web-scraper.lua
-- For real HTTP: use LuaSocket or lua-http

-- Simulate HTTP response
function httpGet(url)
    print("  → Making request to " .. url)
    
    local body
    if string.find(url, "jsonplaceholder") and string.find(url, "/users/") then
        body = '{"id":1,"name":"Leanne Graham","email":"sincere@april.biz"}'
    elseif string.find(url, "jsonplaceholder") and string.find(url, "/posts") then
        body = '[{"id":1,"title":"Sample Post","userId":1}]'
    elseif string.find(url, "example.com") then
        body = '<html><head><title>Example Domain</title></head><body><h1>Example</h1></body></html>'
    else
        body = '<html><body>Not found</body></html>'
    end
    
    return {status=200, body=body}
end

-- Extract title from HTML
function extractTitle(html)
    return string.match(html, "<title[^>]*>(.-)</title>")
end

-- Extract links from HTML
function extractLinks(html)
    local links = {}
    for url, text in string.gmatch(html, '<a%s+[^>]*href="([^"]*)"[^>]*>([^<]*)</a>') do
        table.insert(links, {url=url, text=text})
    end
    return links
end

print("=== Web Scraper Demo ===")
print("Note: Using simulated responses\n")

-- Example 1: Fetch JSON
print("1. Fetching JSON from API:")
local resp1 = httpGet("https://jsonplaceholder.typicode.com/users/1")
print(string.format("   Status: %d", resp1.status))
print("   Body: " .. string.sub(resp1.body, 1, 50) .. "...\n")

-- Example 2: Fetch HTML
print("2. Fetching HTML page:")
local resp2 = httpGet("https://example.com")
local title = extractTitle(resp2.body)
print("   Title: " .. (title or "Not found"))

print("\n✓ Scraping demo complete")
