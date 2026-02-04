#!/usr/bin/env lua

package.path = package.path .. ";./src/?.lua"
local main = require("main")

print("Lua Project Template")
print(main.greet("World"))
