# Lua Project Template

A basic Lua project structure with LuaRocks support.

## Structure

```
lua-project-template/
├── src/
│   └── main.lua                # Main module code
├── tests/
│   └── test_main.lua           # Unit tests
├── app.lua                     # Main application entry point
├── lua-project-1.0.0-1.rockspec  # LuaRocks package specification
└── README.md                  # This file
```

## Setup

```bash
# Install Lua and LuaRocks
# https://www.lua.org/download.html
# https://luarocks.org/#quick-start

# Install dependencies (if any)
luarocks install --only-deps lua-project-1.0.0-1.rockspec
```

## Usage

```bash
# Run the application
lua app.lua

# Or make it executable
chmod +x app.lua
./app.lua
```

## Testing

```bash
# Run tests
lua tests/test_main.lua

# Or run all test files
for f in tests/*.lua; do lua "$f"; done
```

## Build & Install

```bash
# Install locally with LuaRocks
luarocks make lua-project-1.0.0-1.rockspec

# Pack as a rock
luarocks pack lua-project-1.0.0-1.rockspec
```

## Development

1. Install Lua (5.1, 5.2, 5.3, or 5.4)
2. Optionally install LuaRocks for package management
3. Make your changes in `src/`
4. Write tests in `tests/`
5. Run tests with `lua tests/test_main.lua`

## Module Usage

```lua
-- In other Lua files
package.path = package.path .. ";./src/?.lua"
local main = require("main")
print(main.greet("Alice"))
```

## REPL

```bash
# Start Lua REPL
lua
```
