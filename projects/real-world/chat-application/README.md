# Chat Application - Lua Edition

Real-time chat using Lua coroutines.

## Features

- Coroutine-based concurrency
- Multiple chat rooms
- Real-time messaging
- User presence tracking
- Lightweight and fast

## Dependencies

```bash
luarocks install luasocket
luarocks install dkjson
```

## Run

```bash
lua main.lua
```

Server: Port `4001`

## Usage

Connect via telnet or custom client:

```bash
telnet localhost 4001
```

Send JSON messages:
```json
{"type":"join","username":"alice","room":"general"}
{"type":"message","content":"Hello!","room":"general"}
```

## Architecture

- **Coroutines**: Lua's cooperative multitasking
- **Tables**: Flexible data structures
- **LuaSocket**: TCP networking
- **JSON**: Message protocol

## License

MIT
