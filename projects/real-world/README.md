# Lua Real-World Projects

Three lightweight, efficient projects showcasing Lua's simplicity and power.

## Projects

### 1. Blog Engine (`blog-engine/`)
Lightweight blogging platform with pure Lua.

**Features:**
- Pure Lua implementation
- LuaSocket HTTP server
- SQLite database via lsqlite3
- Markdown support
- Coroutines for async operations
- Metatables for OOP design
- Minimal dependencies

**Tech Stack:**
- LuaSocket - Networking
- lsqlite3 - Database
- dkjson - JSON parsing
- md5 - Hashing

**Run:**
```bash
cd blog-engine
luarocks install luasocket lsqlite3 dkjson md5
lua main.lua
```

### 2. Chat Application (`chat-application/`)
Real-time chat using Lua coroutines.

**Features:**
- Coroutine-based concurrency
- Multiple chat rooms
- Real-time messaging
- User presence tracking
- TCP socket networking
- Lightweight and fast

**Tech Stack:**
- LuaSocket - TCP
- Coroutines - Concurrency
- Tables - Data structures
- dkjson - Messages

**Run:**
```bash
cd chat-application
luarocks install luasocket dkjson
lua main.lua
```

### 3. Package Manager (`package-manager/`)
Dependency management with pure Lua.

**Features:**
- JSON manifest parsing
- Dependency resolution
- Simulated installation
- Lock file generation
- Dependency graph visualization
- Pure Lua implementation

**Tech Stack:**
- dkjson - JSON
- Tables - Registry
- Metatables - OOP
- Recursion - Resolution

**Run:**
```bash
cd package-manager
luarocks install dkjson
lua main.lua install
```

## Lua Paradigms Demonstrated

- **Coroutines**: Cooperative multitasking
- **Metatables**: OOP and operator overloading
- **Tables**: Flexible data structures
- **First-Class Functions**: Closures
- **Lightweight Threads**: Coroutines
- **Dynamic Typing**: Flexibility
- **C Integration**: Extension capability

## Common Setup

All projects require:
- Lua 5.4+ or LuaJIT
- LuaRocks package manager

## Learning Path

1. **Package Manager** - Tables and metatables
2. **Blog Engine** - I/O and databases
3. **Chat Application** - Coroutines and networking

## License

MIT
