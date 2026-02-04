# Advanced Lua Programs

This directory contains 8 production-quality advanced Lua programs demonstrating sophisticated programming concepts, algorithms, and design patterns.

## Programs Overview

### 1. multi_threaded_server.lua
**Concurrent TCP Server using Coroutines**

- Non-blocking concurrent client handling
- Coroutine-based lightweight "threading"
- HTTP-like request/response handling
- Connection pooling and management

**Usage:**
```bash
lua multi_threaded_server.lua [port]
lua multi_threaded_server.lua 8080
```

**Requirements:** LuaSocket (optional, includes fallback mock)
```bash
luarocks install luasocket
```

**Features:**
- Handles multiple clients concurrently
- Non-blocking I/O with coroutines
- HTTP and echo server examples
- Graceful error handling

---

### 2. design_patterns.lua
**Classic Design Patterns Adapted to Lua**

Implements 6 design patterns:
1. **Singleton** - Single instance with lazy initialization
2. **Factory** - Object creation abstraction
3. **Observer** - Event subscription/notification system
4. **Strategy** - Interchangeable algorithms (sorting)
5. **Decorator** - Dynamic behavior extension (coffee shop)
6. **Builder** - Step-by-step object construction (computer builder)

**Usage:**
```bash
lua design_patterns.lua
```

**Features:**
- Lua-idiomatic implementations using metatables
- Working examples for each pattern
- Comprehensive documentation

---

### 3. web_framework.lua
**Mini HTTP Framework with Routing and Middleware**

- Express.js-like routing (GET, POST, PUT, DELETE)
- Middleware chain support
- URL parameter extraction
- Query string parsing
- JSON response helpers

**Usage:**
```bash
lua web_framework.lua
# Then visit http://localhost:8080
```

**Requirements:** LuaSocket (optional, includes demo mode)

**Features:**
- Route patterns: `/users/:id`
- Query parameters: `/api/data?limit=10`
- Middleware (logging, headers)
- JSON encoding

---

### 4. database_orm.lua
**Simple ORM with SQLite Support**

- Model definition with schema
- CRUD operations (Create, Read, Update, Delete)
- Query builder with method chaining
- Relationships (one-to-many)

**Usage:**
```bash
lua database_orm.lua
```

**Requirements:** LuaSQLite3 (optional, includes mock)
```bash
luarocks install lsqlite3
```

**Features:**
- `.where()`, `.orderBy()`, `.limit()` chaining
- Automatic schema creation
- In-memory database support
- Association queries

**Example:**
```lua
User:query():where("age", ">", 25):orderBy("name"):get()
```

---

### 5. graph_algorithms.lua
**Graph Algorithms with Test Cases**

Implements 6 algorithms:
1. **BFS** - Breadth-First Search
2. **DFS** - Depth-First Search (recursive & iterative)
3. **Dijkstra** - Shortest path (weighted graphs)
4. **Topological Sort** - Dependency ordering
5. **Cycle Detection** - Directed & undirected
6. **Connected Components** - Graph connectivity

**Usage:**
```bash
lua graph_algorithms.lua
```

**Features:**
- Adjacency list representation
- Weighted and unweighted graphs
- Directed and undirected support
- Comprehensive test suite
- Path reconstruction

---

### 6. compression_tool.lua
**Huffman Coding Compression Tool**

- Character frequency analysis
- Huffman tree construction
- Binary encoding/decoding
- Compression statistics

**Usage:**
```bash
lua compression_tool.lua demo
lua compression_tool.lua compress "text to compress"
lua compression_tool.lua stats "analyze this text"
```

**Features:**
- Priority queue (min-heap) implementation
- Variable-length prefix-free codes
- Compression ratio calculation
- Visual frequency analysis

**Example Output:**
```
Original size: 88 bits
Compressed size: 45 bits
Space saved: 48.86%
```

---

### 7. memory_pool.lua
**Object Pool Pattern for Performance**

- Object pooling for memory efficiency
- Automatic pool expansion
- Performance benchmarks
- Specialized pools (Vector2D, Particle, Table)

**Usage:**
```bash
lua memory_pool.lua          # Run full demo
lua memory_pool.lua bench    # Run benchmarks only
lua memory_pool.lua particle # Particle system example
```

**Features:**
- Reuse rate statistics
- Peak usage tracking
- Performance comparisons
- Real-world examples (particles, bullets)

**Performance:**
- ~2-3x faster than regular allocation
- Reduced garbage collection pressure
- Lower latency spikes

---

### 8. lexer_parser.lua
**Expression Lexer and Parser with AST**

- Tokenization (lexical analysis)
- Recursive descent parser
- Abstract Syntax Tree construction
- Expression evaluation
- Variable assignment

**Usage:**
```bash
lua lexer_parser.lua                         # Run demo
lua lexer_parser.lua "2 + 3 * 4"            # Evaluate expression
lua lexer_parser.lua "x = 5; y = 10; x + y" # With variables
```

**Supported Operations:**
- Arithmetic: `+`, `-`, `*`, `/`, `^`
- Parentheses: `(`, `)`
- Variables: assignment and reference
- Proper operator precedence

**Grammar:**
```
expression := term (('+' | '-') term)*
term       := factor (('*' | '/') factor)*
factor     := power ('^' power)*
power      := number | identifier | '(' expression ')'
```

---

## Installation

### Installing Lua

**Ubuntu/Debian:**
```bash
sudo apt-get install lua5.3
```

**macOS:**
```bash
brew install lua
```

**Windows:**
Download from [lua.org](https://www.lua.org/download.html)

### Installing Optional Dependencies

**LuaRocks (package manager):**
```bash
# Ubuntu/Debian
sudo apt-get install luarocks

# macOS
brew install luarocks
```

**LuaSocket:**
```bash
luarocks install luasocket
```

**LuaSQLite3:**
```bash
luarocks install lsqlite3
```

**Note:** All programs include fallback implementations and work without external dependencies for demonstration purposes.

---

## Lua Idioms Used

### Metatables for OOP
```lua
local MyClass = {}
MyClass.__index = MyClass

function MyClass:new()
  local self = setmetatable({}, MyClass)
  return self
end
```

### Coroutines for Concurrency
```lua
local co = coroutine.create(function()
  -- concurrent work
  coroutine.yield()
end)
coroutine.resume(co)
```

### Method Chaining
```lua
query:where("age", ">", 25):orderBy("name"):limit(10):get()
```

### Table as Data Structure
```lua
-- Array
local arr = {1, 2, 3}

-- Dictionary
local dict = {name = "Alice", age = 30}

-- Mixed
local mixed = {1, 2, name = "test"}
```

### Closure Pattern
```lua
function counter()
  local count = 0
  return function()
    count = count + 1
    return count
  end
end
```

---

## Testing

All programs include built-in demos and test cases. Run each program without arguments to see demonstrations:

```bash
lua design_patterns.lua      # See all 6 patterns
lua graph_algorithms.lua     # Run algorithm test suite
lua compression_tool.lua     # Interactive compression demo
lua memory_pool.lua          # Pooling benchmarks
lua lexer_parser.lua         # Parser examples
lua database_orm.lua         # ORM demonstrations
```

---

## Learning Objectives

By studying these programs, you'll learn:

1. **Advanced Lua Techniques**
   - Metatables and metamethods
   - Coroutines for concurrency
   - Closures and lexical scoping
   - Module patterns

2. **Algorithms & Data Structures**
   - Graph algorithms (BFS, DFS, Dijkstra)
   - Priority queues (heaps)
   - Hash tables and sets
   - Trees (Huffman, AST)

3. **Design Patterns**
   - Creational: Singleton, Factory, Builder
   - Structural: Decorator
   - Behavioral: Observer, Strategy

4. **Software Engineering**
   - OOP in Lua
   - Error handling
   - Performance optimization
   - API design

5. **Practical Applications**
   - Network servers
   - Web frameworks
   - Database abstraction
   - Compilers/interpreters

---

## Performance Considerations

### Memory Management
- Lua uses automatic garbage collection
- Object pooling reduces GC pressure
- Reuse tables when possible

### Optimization Tips
1. **Local variables** are faster than globals
2. **Cache table lookups** in loops
3. **Use coroutines** instead of threads
4. **Preallocate tables** when size is known
5. **Profile before optimizing** - measure, don't guess

### Benchmarking
Use `memory_pool.lua` to see real performance comparisons between pooled and non-pooled object creation.

---

## Extensions & Challenges

### Beginner
1. Add new routes to `web_framework.lua`
2. Implement new design patterns
3. Create custom graph algorithms
4. Add more operators to `lexer_parser.lua`

### Intermediate
1. Add SSL/TLS to `multi_threaded_server.lua`
2. Implement query caching in `database_orm.lua`
3. Add A* pathfinding to `graph_algorithms.lua`
4. Implement LZ77 compression in `compression_tool.lua`

### Advanced
1. Build a complete web application
2. Add transactions to the ORM
3. Create a visual graph editor
4. Build a complete programming language

---

## Resources

### Official Documentation
- [Lua 5.3 Reference Manual](https://www.lua.org/manual/5.3/)
- [Programming in Lua (PIL)](https://www.lua.org/pil/)

### Libraries
- [LuaSocket](http://w3.impa.br/~diego/software/luasocket/)
- [LuaSQLite3](http://lua.sqlite.org/)
- [LuaRocks](https://luarocks.org/)

### Learning
- [Lua Users Wiki](http://lua-users.org/wiki/)
- [Awesome Lua](https://github.com/LewisJEllis/awesome-lua)

---

## License

These programs are provided as educational examples. Feel free to use, modify, and learn from them.

## Contributing

Found a bug or have an improvement? These are learning examples - feel free to enhance them!

---

## Summary

All 8 programs are production-quality with:
- ✅ Proper error handling
- ✅ Comprehensive documentation
- ✅ Working demonstrations
- ✅ Lua idioms (metatables, coroutines, OOP)
- ✅ Fallback implementations for missing dependencies
- ✅ Performance considerations
- ✅ Real-world applications

**Total Lines:** ~8,000+ lines of well-documented, production-quality Lua code.

Enjoy learning advanced Lua programming! 🌙
