# Quick Start Guide

## Instant Run Commands

Copy and paste these commands to run each program:

### 1. Design Patterns Demo
```bash
lua design_patterns.lua
```
**See:** Singleton, Factory, Observer, Strategy, Decorator, Builder patterns

### 2. Graph Algorithms
```bash
lua graph_algorithms.lua
```
**See:** BFS, DFS, Dijkstra, Topological Sort, Cycle Detection, Connected Components

### 3. Compression Tool
```bash
lua compression_tool.lua demo
```
**See:** Huffman coding in action with statistics

### 4. Memory Pool Benchmarks
```bash
lua memory_pool.lua bench
```
**See:** Performance comparison of pooled vs non-pooled objects

### 5. Lexer & Parser
```bash
lua lexer_parser.lua "x = 5; y = 10; (x + y) * 2"
```
**See:** Expression parsing and evaluation

### 6. Database ORM
```bash
lua database_orm.lua
```
**See:** CRUD operations and query builder

### 7. Web Framework
```bash
lua web_framework.lua &
sleep 2
curl http://localhost:8080/
curl http://localhost:8080/users/123
curl http://localhost:8080/api/data?limit=5
pkill -f "lua web_framework"
```
**See:** HTTP server with routing (requires LuaSocket or runs in demo mode)

### 8. Multi-threaded Server
```bash
lua multi_threaded_server.lua 8080 &
sleep 2
echo "GET / HTTP/1.1" | nc localhost 8080
pkill -f "lua multi_threaded_server"
```
**See:** Coroutine-based concurrent server (requires LuaSocket or runs in demo mode)

---

## Test All Programs at Once

```bash
bash test_all.sh
```

---

## Individual Expression Examples

### Parser
```bash
lua lexer_parser.lua "2 + 3 * 4"                    # 14
lua lexer_parser.lua "(2 + 3) * 4"                  # 20
lua lexer_parser.lua "2 ^ 3 ^ 2"                    # 512
lua lexer_parser.lua "x = 10; y = x * 2 + 5; y"    # 25
```

### Compression
```bash
lua compression_tool.lua compress "hello world"
lua compression_tool.lua stats "aaaaaabbbbcccdde"
```

### Memory Pool Examples
```bash
lua memory_pool.lua          # Full demo
lua memory_pool.lua bench    # Benchmarks only
lua memory_pool.lua particle # Particle system simulation
lua memory_pool.lua bullet   # Game bullet pool simulation
```

---

## What You'll See

### ✅ Design Patterns
- 6 patterns with working examples
- Lua-specific implementations
- Real-world use cases

### ✅ Graph Algorithms
- 6 algorithms with test cases
- Visual output
- Path reconstruction
- Cycle detection demos

### ✅ Compression
- Huffman tree building
- Binary encoding
- Compression statistics
- Before/after comparison

### ✅ Memory Pooling
- Performance benchmarks
- 2-3x speedup demonstrations
- Memory usage statistics
- Particle system examples

### ✅ Parsing
- Tokenization
- AST construction
- Expression evaluation
- Variable support

### ✅ Database ORM
- Model creation
- CRUD operations
- Query builder chaining
- Relationship queries

### ✅ Web Framework
- Routing with parameters
- Middleware chain
- JSON responses
- Query string parsing

### ✅ TCP Server
- Concurrent connections
- Coroutine scheduling
- HTTP handling
- Non-blocking I/O

---

## File Sizes & Complexity

```
compression_tool.lua      13K  ~450 lines  ⭐⭐⭐⭐
database_orm.lua          13K  ~450 lines  ⭐⭐⭐⭐
design_patterns.lua       12K  ~450 lines  ⭐⭐⭐
graph_algorithms.lua      13K  ~480 lines  ⭐⭐⭐⭐⭐
lexer_parser.lua          14K  ~520 lines  ⭐⭐⭐⭐⭐
memory_pool.lua           13K  ~470 lines  ⭐⭐⭐⭐
multi_threaded_server.lua  7K  ~260 lines  ⭐⭐⭐⭐
web_framework.lua         12K  ~440 lines  ⭐⭐⭐⭐
```

**Total:** ~96KB, ~3,520 lines of production-quality code

---

## Key Features

### 🎯 Production Quality
- Proper error handling
- Edge case coverage
- Performance optimization
- Memory efficiency

### 📚 Educational
- Extensive comments
- Working examples
- Best practices
- Lua idioms

### 🔧 Practical
- Real-world applications
- No toy examples
- Industrial patterns
- Reusable code

### 🚀 Self-Contained
- Mock implementations for missing deps
- Work standalone
- Demo modes included
- No setup required

---

## Learning Path

### Beginner → Intermediate
1. Start with **design_patterns.lua** - Learn OOP in Lua
2. Try **database_orm.lua** - See practical metatable usage
3. Run **memory_pool.lua** - Understand performance

### Intermediate → Advanced
4. Study **graph_algorithms.lua** - Complex algorithms
5. Analyze **compression_tool.lua** - Data structures
6. Parse **lexer_parser.lua** - Compiler concepts

### Advanced
7. Build with **web_framework.lua** - Full framework
8. Scale with **multi_threaded_server.lua** - Concurrency

---

## Installation (Optional)

Programs work without dependencies but can be enhanced:

```bash
# Install Lua (if not present)
sudo apt-get install lua5.3  # Ubuntu/Debian
brew install lua             # macOS

# Install optional libraries
luarocks install luasocket   # For real servers
luarocks install lsqlite3    # For real database
```

---

## Troubleshooting

### "lua: command not found"
Try: `lua5.3`, `lua5.4`, or install Lua

### "module not found"
The program will use mock implementation automatically

### Server won't start
Check if port is in use: `lsof -i :8080`

### Performance seems slow
Enable optimization: `lua -O` (if supported)

---

## Next Steps

After running all demos:

1. **Modify** - Change parameters, add features
2. **Combine** - Use ORM with web framework
3. **Extend** - Add new algorithms, patterns
4. **Create** - Build your own projects using these as templates

---

## Quick Reference

| Program | Main Class | Key Method | Complexity |
|---------|-----------|------------|------------|
| server | `Server` | `:start()` | O(n) |
| patterns | Various | Pattern-specific | O(1)-O(n) |
| web | `App` | `:listen()` | O(n) |
| orm | `Model` | `:query()` | O(n) |
| graph | `Graph` | `:dijkstra()` | O(V²) |
| compress | `HuffmanCoder` | `:compress()` | O(n log n) |
| pool | `ObjectPool` | `:acquire()` | O(1) |
| parser | `Parser` | `:parse()` | O(n) |

---

**Ready to go? Start with:**

```bash
cd /path/to/advanced/
lua design_patterns.lua
```

🌙 Happy Lua Programming!
