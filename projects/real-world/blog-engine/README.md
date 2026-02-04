# Blog Engine - Lua Edition

Lightweight blogging platform built with pure Lua.

## Features

- Pure Lua implementation
- LuaSocket for HTTP server
- SQLite database (via lsqlite3)
- Markdown support
- Coroutines for async operations
- Minimal dependencies

## Dependencies

```bash
# Install LuaRocks packages
luarocks install luasocket
luarocks install lsqlite3
luarocks install dkjson
luarocks install md5
```

## Run

```bash
lua main.lua
```

Server: `http://localhost:4000`

## API

**List Posts**
```bash
curl http://localhost:4000/api/posts
```

**View Post**
```bash
curl http://localhost:4000/api/posts/welcome-to-lua-blog
```

## Architecture

- **Coroutines**: Lua's built-in concurrency
- **Metatables**: OOP-style design
- **LuaSocket**: HTTP networking
- **SQLite**: Embedded database

## License

MIT
