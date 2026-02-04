#!/usr/bin/env lua
--[[
  File Reader - Read and display file contents
  Run: lua file-reader.lua <filename>
]]

if #arg ~= 1 then
    print("Usage: lua file-reader.lua <filename>")
    os.exit(1)
end

local filename = arg[1]

local file, err = io.open(filename, "r")
if not file then
    if err:find("No such file") then
        print(string.format("Error: File '%s' not found", filename))
    elseif err:find("Permission denied") then
        print(string.format("Error: Permission denied to read '%s'", filename))
    else
        print(string.format("Error reading file: %s", err))
    end
    os.exit(1)
end

local contents = file:read("*all")
file:close()

print(string.format("=== Contents of %s ===", filename))
io.write(contents)
print(string.format("\n=== End of file (%d characters) ===", #contents))
