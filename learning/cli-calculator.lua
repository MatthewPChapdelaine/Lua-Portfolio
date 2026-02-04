#!/usr/bin/env lua
--[[
  CLI Calculator - Perform basic arithmetic operations
  Run: lua cli-calculator.lua
]]

print("=== CLI Calculator ===")
print("Operations: +, -, *, /")

io.write("Enter first number: ")
local num1_str = io.read()
local num1 = tonumber(num1_str)

if not num1 then
    print("Error: Invalid number input")
    os.exit(1)
end

io.write("Enter operator (+, -, *, /): ")
local operator = io.read()

io.write("Enter second number: ")
local num2_str = io.read()
local num2 = tonumber(num2_str)

if not num2 then
    print("Error: Invalid number input")
    os.exit(1)
end

local result

if operator == "+" then
    result = num1 + num2
elseif operator == "-" then
    result = num1 - num2
elseif operator == "*" then
    result = num1 * num2
elseif operator == "/" then
    if num2 == 0 then
        print("Error: Cannot divide by zero")
        os.exit(1)
    end
    result = num1 / num2
else
    print("Error: Invalid operator")
    os.exit(1)
end

print(string.format("Result: %g %s %g = %g", num1, operator, num2, result))
