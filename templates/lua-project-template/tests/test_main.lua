package.path = package.path .. ";./src/?.lua"
local main = require("main")

-- Simple test framework
local function test(name, fn)
    local success, err = pcall(fn)
    if success then
        print("✓ " .. name)
    else
        print("✗ " .. name)
        print("  " .. tostring(err))
        os.exit(1)
    end
end

local function assert_equal(actual, expected)
    if actual ~= expected then
        error(string.format("Expected '%s', got '%s'", expected, actual))
    end
end

-- Tests
test("greet returns greeting for Alice", function()
    assert_equal(main.greet("Alice"), "Hello, Alice!")
end)

test("greet returns greeting for Bob", function()
    assert_equal(main.greet("Bob"), "Hello, Bob!")
end)

test("greet with empty string", function()
    assert_equal(main.greet(""), "Hello, !")
end)

print("\nAll tests passed!")
