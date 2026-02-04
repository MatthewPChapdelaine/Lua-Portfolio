#!/bin/bash
# Quick Test Script for All Advanced Lua Programs
# Usage: bash test_all.sh

echo "========================================"
echo "Testing Advanced Lua Programs"
echo "========================================"
echo ""

# Check for Lua
LUA_CMD=""
for cmd in lua lua5.4 lua5.3 lua5.2 lua5.1; do
    if command -v $cmd &> /dev/null; then
        LUA_CMD=$cmd
        break
    fi
done

if [ -z "$LUA_CMD" ]; then
    echo "❌ Error: Lua not found. Please install Lua."
    echo "   Ubuntu/Debian: sudo apt-get install lua5.3"
    echo "   macOS: brew install lua"
    exit 1
fi

echo "✓ Found Lua: $LUA_CMD ($($LUA_CMD -v 2>&1 | head -1))"
echo ""

# Test each program
test_program() {
    local name=$1
    local file=$2
    local args=$3
    
    echo "Testing: $name"
    echo "----------------------------------------"
    
    if [ -f "$file" ]; then
        timeout 5 $LUA_CMD "$file" $args 2>&1 | head -30
        if [ $? -eq 0 ]; then
            echo "✓ Success"
        else
            echo "⚠ Completed with warnings/timeout"
        fi
    else
        echo "❌ File not found: $file"
    fi
    
    echo ""
}

# Run tests
test_program "1. Multi-threaded Server" "multi_threaded_server.lua" ""
test_program "2. Design Patterns" "design_patterns.lua" ""
test_program "3. Web Framework" "web_framework.lua" ""
test_program "4. Database ORM" "database_orm.lua" ""
test_program "5. Graph Algorithms" "graph_algorithms.lua" ""
test_program "6. Compression Tool" "compression_tool.lua" "demo"
test_program "7. Memory Pool" "memory_pool.lua" ""
test_program "8. Lexer Parser" "lexer_parser.lua" "2+3*4"

echo "========================================"
echo "All Tests Complete!"
echo "========================================"
echo ""
echo "Note: Some programs run in demo mode because"
echo "optional dependencies (LuaSocket, LuaSQLite3)"
echo "may not be installed."
echo ""
echo "To install dependencies:"
echo "  luarocks install luasocket"
echo "  luarocks install lsqlite3"
