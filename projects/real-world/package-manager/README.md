# Package Manager - Lua Edition

Dependency management tool built with pure Lua.

## Features

- JSON manifest parsing
- Dependency resolution
- Simulated installation
- Lock file generation
- Dependency graph visualization
- Pure Lua implementation

## Dependencies

```bash
luarocks install dkjson
```

## Run

```bash
lua main.lua install  # Install dependencies
lua main.lua list     # List installed
lua main.lua graph    # Show graph
```

## Example

```json
{
  "name": "my-project",
  "version": "1.0.0",
  "dependencies": [
    {"name": "luasocket", "constraint": "^3.0.0"},
    {"name": "dkjson", "constraint": "*"}
  ]
}
```

## Architecture

- **Tables**: Core data structure
- **Metatables**: OOP patterns
- **Recursion**: Dependency resolution
- **JSON**: Manifest format

## License

MIT
