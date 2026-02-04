#!/bin/bash
# Quick test script for all expert-level Lua programs
# Usage: ./test_all.sh

echo "=== Testing Expert-Level Lua Programs ==="
echo ""

# Check for Lua
if ! command -v lua &> /dev/null && ! command -v luajit &> /dev/null; then
    echo "Error: Lua not found. Please install Lua 5.3+ or LuaJIT"
    echo "  Ubuntu/Debian: sudo apt-get install lua5.3"
    echo "  macOS: brew install lua"
    exit 1
fi

LUA_CMD=$(command -v lua || command -v luajit)
echo "Using: $LUA_CMD"
echo ""

# Test each program
programs=(
    "compiler_interpreter.lua"
    "distributed_system.lua"
    "machine_learning.lua"
    "async_task_queue.lua"
    "protocol_implementation.lua"
    "real_time_system.lua"
)

for program in "${programs[@]}"; do
    echo "=========================================="
    echo "Testing: $program"
    echo "=========================================="
    
    if [ -f "$program" ]; then
        timeout 30 $LUA_CMD "$program" 2>&1 | head -100
        
        if [ $? -eq 0 ]; then
            echo "✓ $program completed successfully"
        elif [ $? -eq 124 ]; then
            echo "⚠ $program timed out (30s limit)"
        else
            echo "✗ $program failed"
        fi
    else
        echo "✗ $program not found"
    fi
    
    echo ""
    sleep 1
done

echo "=========================================="
echo "All tests complete!"
echo "=========================================="
echo ""
echo "File Statistics:"
ls -lh *.lua
echo ""
wc -l *.lua | tail -1
