# Expert Lua Programs - Quick Reference

## 📚 Program Summary

| Program | Size | Focus | Key Features |
|---------|------|-------|--------------|
| **compiler_interpreter.lua** | 27KB | Language Design | Lexer, Parser, AST, REPL |
| **distributed_system.lua** | 19KB | Consensus | Raft, Leader Election, Log Replication |
| **machine_learning.lua** | 18KB | ML Algorithms | Neural Nets, Regression, Pure Lua |
| **async_task_queue.lua** | 17KB | Job Processing | Priority Queue, Workers, Retries, DLQ |
| **protocol_implementation.lua** | 19KB | Networking | WebSocket, Frames, Binary Protocol |
| **real_time_system.lua** | 20KB | Stream Processing | Windows, Aggregations, Backpressure |

**Total**: 4,033 lines of expert-level Lua code

---

## 🚀 Quick Start

```bash
# Run any program
lua <program_name>.lua

# Or use test script
./test_all.sh
```

---

## 💡 Key Concepts by Program

### 1. Compiler & Interpreter
```lua
-- Lexer tokenizes source code
local lexer = Lexer.new("var x = 10;")
local tokens = lexer:scanTokens()

-- Parser builds AST
local parser = Parser.new(tokens)
local ast = parser:parse()

-- Interpreter executes
local interpreter = Interpreter.new()
interpreter:interpret(ast)
```

**Learn**: Language design, parsing, symbol tables, metatables

---

### 2. Distributed System
```lua
-- Create 5-node cluster
local cluster = RaftCluster.new(5)

-- Submit request to leader
cluster:submitRequest({
    type = "SET",
    key = "name",
    value = "Alice"
})

-- Process consensus
cluster:tick()
```

**Learn**: Consensus algorithms, leader election, fault tolerance

---

### 3. Machine Learning
```lua
-- Create neural network: 2 inputs, 4 hidden, 1 output
local nn = NeuralNetwork.new(2, {4}, 1, "sigmoid")

-- Train on XOR problem
nn:train(inputs, targets, 1000)

-- Predict
local output = nn:predict({1, 0})
```

**Learn**: Backpropagation, gradient descent, matrix operations

---

### 4. Async Task Queue
```lua
-- Create queue with 4 workers
local queue = TaskQueue.new(4)
queue:start()

-- Enqueue task with priority and retry
queue:enqueue(my_function, {arg1, arg2}, {
    priority = 1,
    max_retries = 3,
    retry_delay = 1.0
})

-- Process tasks
queue:tick()
```

**Learn**: Coroutines, priority queues, exponential backoff

---

### 5. WebSocket Protocol
```lua
-- Create WebSocket server
local server = WebSocketServer.new("*", 8080)

server.on_message = function(ws, message)
    server:broadcast("Echo: " .. message)
end

server:start()

-- Process connections
server:tick()
```

**Learn**: Binary protocols, framing, state machines

---

### 6. Real-Time Streaming
```lua
-- Create stream with transformations
local stream = StreamBuilder.create()
    :filter(function(data) return data > 20 end)
    :map(function(data) return data * 2 end)
    :windowTumbling(1000)
    :aggregate(Aggregator.average())
    :forEach(function(result) print(result) end)

-- Emit events
stream:emit(value)
stream:tick()
```

**Learn**: Stream processing, windowing, aggregations

---

## 🎯 Lua Techniques Demonstrated

### Metatables
- OOP class systems
- Operator overloading
- Environment scoping
- Property access control

### Coroutines
- Cooperative multitasking
- Worker pools
- Event loops
- State machines

### Tables
- Arrays and dictionaries
- Sparse matrices
- Priority heaps
- Message queues

### Closures
- Function factories
- Callback systems
- Lexical scoping
- Private state

---

## 📊 Complexity Levels

```
Simple → Complex
───────────────────────────────────────────────────
ML         → Interpreter → Task Queue → Stream → Protocol → Distributed
(Math)       (Parsing)     (Concurrency) (Time)   (Binary)   (Consensus)
```

---

## 🔧 Common Operations

### Using as Modules
```lua
-- Import as module
local ML = require("machine_learning")
local Queue = require("async_task_queue")
local Stream = require("real_time_system")

-- Use components
local nn = ML.NeuralNetwork.new(2, {4}, 1)
local queue = Queue.TaskQueue.new(4)
local stream = Stream.StreamBuilder.create()
```

### Error Handling
```lua
-- All programs use pcall for safety
local success, result = pcall(function()
    -- Your code here
end)

if not success then
    print("Error: " .. result)
end
```

### Configuration
```lua
-- Most programs accept options
TaskQueue.new(4, {
    rate_limit = 10,
    rate_window = 1
})

Task.new(id, func, args, {
    priority = 5,
    max_retries = 3,
    retry_delay = 1,
    timeout = 30
})
```

---

## 🎓 Learning Exercises

1. **Compiler**: Add function return statements and recursion
2. **Distributed**: Implement log compaction
3. **ML**: Add convolutional layers
4. **Queue**: Add job persistence with file storage
5. **Protocol**: Implement WebSocket client
6. **Stream**: Add custom window types

---

## 🐛 Debugging Tips

```lua
-- Add debug prints
print(string.format("[DEBUG] Value: %s", value))

-- Inspect tables
function dump(o)
    if type(o) == 'table' then
        local s = '{ '
        for k,v in pairs(o) do
            s = s .. '['..k..'] = ' .. dump(v) .. ','
        end
        return s .. '} '
    else
        return tostring(o)
    end
end
```

---

## ⚡ Performance Tips

1. **Localize**: Store frequently used functions in local variables
2. **Pre-allocate**: Size tables when possible
3. **Cache**: Store computed values
4. **Avoid**: Creating tables in hot loops
5. **Use**: LuaJIT for 5-10x speedup

---

## 📖 Further Reading

- **Programming in Lua**: Official Lua reference
- **Lua Performance Tips**: lua-users.org/wiki/OptimisationTips
- **LuaJIT**: luajit.org for performance
- **Design Patterns**: Gang of Four patterns in Lua

---

## 🏆 Achievement Unlocked

By understanding these programs, you now know:
- ✅ How to build a programming language
- ✅ How distributed consensus works
- ✅ How machine learning algorithms function
- ✅ How to build production job queues
- ✅ How network protocols are implemented
- ✅ How stream processing systems work

**You're now an expert Lua programmer!** 🎉
