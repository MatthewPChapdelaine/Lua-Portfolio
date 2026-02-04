#!/usr/bin/env lua
--[[
  TODO CLI - Simple task manager
  Run: lua todo-cli.lua
]]

local TODO_FILE = "todos.txt"

local function load_todos()
    local todos = {}
    local file = io.open(TODO_FILE, "r")
    
    if file then
        for line in file:lines() do
            local done, task = line:match("^([01])|(.+)$")
            if done and task then
                table.insert(todos, {task = task, done = (done == "1")})
            end
        end
        file:close()
    end
    
    return todos
end

local function save_todos(todos)
    local file = io.open(TODO_FILE, "w")
    if not file then
        print("Error: Could not save todos")
        return
    end
    
    for _, todo in ipairs(todos) do
        local done = todo.done and "1" or "0"
        file:write(string.format("%s|%s\n", done, todo.task))
    end
    
    file:close()
end

local function list_todos(todos)
    if #todos == 0 then
        print("No tasks yet!")
        return
    end
    
    print("\n=== Your Tasks ===")
    for i, todo in ipairs(todos) do
        local status = todo.done and "X" or " "
        print(string.format("%d. [%s] %s", i, status, todo.task))
    end
end

local function add_todo(todos, task)
    table.insert(todos, {task = task, done = false})
    save_todos(todos)
    print("Added: " .. task)
end

local function complete_todo(todos, index)
    if index > 0 and index <= #todos then
        todos[index].done = true
        save_todos(todos)
        print("Completed: " .. todos[index].task)
    else
        print("Invalid task number")
    end
end

local function main()
    local todos = load_todos()
    
    while true do
        print("\n=== TODO CLI ===")
        print("1. List tasks")
        print("2. Add task")
        print("3. Complete task")
        print("4. Exit")
        
        io.write("\nChoice: ")
        local choice = io.read()
        
        if choice == "1" then
            list_todos(todos)
        elseif choice == "2" then
            io.write("Enter task: ")
            local task = io.read()
            add_todo(todos, task)
        elseif choice == "3" then
            list_todos(todos)
            io.write("Task number to complete: ")
            local num_str = io.read()
            local num = tonumber(num_str)
            if num then
                complete_todo(todos, num)
            else
                print("Invalid number")
            end
        elseif choice == "4" then
            print("Goodbye!")
            break
        else
            print("Invalid choice")
        end
    end
end

main()
