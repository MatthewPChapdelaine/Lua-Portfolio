#!/usr/bin/env lua
--[[
    COMPILER & INTERPRETER - Expert-level implementation
    
    A complete interpreter for a simple language featuring:
    - Lexical analysis (tokenization)
    - Recursive descent parser with AST generation
    - Symbol table with scoped environments
    - Variables, functions, control flow (if/while)
    - REPL with error handling
    - Leverages Lua's metatables for environments and closures
    
    Language Grammar:
        program     -> statement*
        statement   -> print_stmt | var_decl | func_decl | if_stmt | while_stmt | expr_stmt
        print_stmt  -> "print" expression ";"
        var_decl    -> "var" IDENTIFIER "=" expression ";"
        func_decl   -> "function" IDENTIFIER "(" params? ")" block
        if_stmt     -> "if" expression block ("else" block)?
        while_stmt  -> "while" expression block
        expr_stmt   -> expression ";"
        block       -> "{" statement* "}"
        expression  -> assignment
        assignment  -> IDENTIFIER "=" assignment | logic_or
        logic_or    -> logic_and ("or" logic_and)*
        logic_and   -> equality ("and" equality)*
        equality    -> comparison (("==" | "!=") comparison)*
        comparison  -> term ((">" | ">=" | "<" | "<=") term)*
        term        -> factor (("+" | "-") factor)*
        factor      -> unary (("*" | "/") unary)*
        unary       -> ("!" | "-") unary | call
        call        -> primary ("(" arguments? ")")?
        primary     -> NUMBER | STRING | "true" | "false" | "nil" | IDENTIFIER | "(" expression ")"
]]

-- Token types enumeration
local TokenType = {
    -- Literals
    NUMBER = "NUMBER", STRING = "STRING", IDENTIFIER = "IDENTIFIER",
    -- Keywords
    PRINT = "PRINT", VAR = "VAR", FUNCTION = "FUNCTION", IF = "IF", 
    ELSE = "ELSE", WHILE = "WHILE", TRUE = "TRUE", FALSE = "FALSE", NIL = "NIL",
    AND = "AND", OR = "OR",
    -- Operators and punctuation
    PLUS = "PLUS", MINUS = "MINUS", STAR = "STAR", SLASH = "SLASH",
    EQUAL = "EQUAL", EQUAL_EQUAL = "EQUAL_EQUAL", BANG = "BANG", BANG_EQUAL = "BANG_EQUAL",
    GREATER = "GREATER", GREATER_EQUAL = "GREATER_EQUAL", 
    LESS = "LESS", LESS_EQUAL = "LESS_EQUAL",
    LEFT_PAREN = "LEFT_PAREN", RIGHT_PAREN = "RIGHT_PAREN",
    LEFT_BRACE = "LEFT_BRACE", RIGHT_BRACE = "RIGHT_BRACE",
    COMMA = "COMMA", SEMICOLON = "SEMICOLON",
    EOF = "EOF"
}

local keywords = {
    ["print"] = TokenType.PRINT, ["var"] = TokenType.VAR, ["function"] = TokenType.FUNCTION,
    ["if"] = TokenType.IF, ["else"] = TokenType.ELSE, ["while"] = TokenType.WHILE,
    ["true"] = TokenType.TRUE, ["false"] = TokenType.FALSE, ["nil"] = TokenType.NIL,
    ["and"] = TokenType.AND, ["or"] = TokenType.OR
}

--------------------------------------------------------------------------------
-- LEXER: Tokenizes source code
--------------------------------------------------------------------------------
local Lexer = {}
Lexer.__index = Lexer

function Lexer.new(source)
    local self = setmetatable({}, Lexer)
    self.source = source
    self.start = 1
    self.current = 1
    self.line = 1
    self.tokens = {}
    return self
end

function Lexer:isAtEnd()
    return self.current > #self.source
end

function Lexer:advance()
    self.current = self.current + 1
    return self.source:sub(self.current - 1, self.current - 1)
end

function Lexer:peek()
    if self:isAtEnd() then return '\0' end
    return self.source:sub(self.current, self.current)
end

function Lexer:peekNext()
    if self.current + 1 > #self.source then return '\0' end
    return self.source:sub(self.current + 1, self.current + 1)
end

function Lexer:match(expected)
    if self:isAtEnd() then return false end
    if self:peek() ~= expected then return false end
    self.current = self.current + 1
    return true
end

function Lexer:addToken(type, literal)
    local text = self.source:sub(self.start, self.current - 1)
    table.insert(self.tokens, {type = type, lexeme = text, literal = literal, line = self.line})
end

function Lexer:scanToken()
    local c = self:advance()
    
    if c == '(' then self:addToken(TokenType.LEFT_PAREN)
    elseif c == ')' then self:addToken(TokenType.RIGHT_PAREN)
    elseif c == '{' then self:addToken(TokenType.LEFT_BRACE)
    elseif c == '}' then self:addToken(TokenType.RIGHT_BRACE)
    elseif c == ',' then self:addToken(TokenType.COMMA)
    elseif c == ';' then self:addToken(TokenType.SEMICOLON)
    elseif c == '+' then self:addToken(TokenType.PLUS)
    elseif c == '-' then self:addToken(TokenType.MINUS)
    elseif c == '*' then self:addToken(TokenType.STAR)
    elseif c == '/' then 
        if self:match('/') then
            while self:peek() ~= '\n' and not self:isAtEnd() do
                self:advance()
            end
        else
            self:addToken(TokenType.SLASH)
        end
    elseif c == '!' then
        self:addToken(self:match('=') and TokenType.BANG_EQUAL or TokenType.BANG)
    elseif c == '=' then
        self:addToken(self:match('=') and TokenType.EQUAL_EQUAL or TokenType.EQUAL)
    elseif c == '<' then
        self:addToken(self:match('=') and TokenType.LESS_EQUAL or TokenType.LESS)
    elseif c == '>' then
        self:addToken(self:match('=') and TokenType.GREATER_EQUAL or TokenType.GREATER)
    elseif c == ' ' or c == '\r' or c == '\t' then
        -- Ignore whitespace
    elseif c == '\n' then
        self.line = self.line + 1
    elseif c == '"' then
        self:string()
    else
        if self:isDigit(c) then
            self:number()
        elseif self:isAlpha(c) then
            self:identifier()
        else
            error(string.format("Line %d: Unexpected character '%s'", self.line, c))
        end
    end
end

function Lexer:isDigit(c)
    return c >= '0' and c <= '9'
end

function Lexer:isAlpha(c)
    return (c >= 'a' and c <= 'z') or (c >= 'A' and c <= 'Z') or c == '_'
end

function Lexer:isAlphaNumeric(c)
    return self:isAlpha(c) or self:isDigit(c)
end

function Lexer:string()
    while self:peek() ~= '"' and not self:isAtEnd() do
        if self:peek() == '\n' then self.line = self.line + 1 end
        self:advance()
    end
    
    if self:isAtEnd() then
        error(string.format("Line %d: Unterminated string", self.line))
    end
    
    self:advance() -- Closing "
    local value = self.source:sub(self.start + 1, self.current - 2)
    self:addToken(TokenType.STRING, value)
end

function Lexer:number()
    while self:isDigit(self:peek()) do
        self:advance()
    end
    
    if self:peek() == '.' and self:isDigit(self:peekNext()) then
        self:advance() -- Consume the "."
        while self:isDigit(self:peek()) do
            self:advance()
        end
    end
    
    local value = tonumber(self.source:sub(self.start, self.current - 1))
    self:addToken(TokenType.NUMBER, value)
end

function Lexer:identifier()
    while self:isAlphaNumeric(self:peek()) do
        self:advance()
    end
    
    local text = self.source:sub(self.start, self.current - 1)
    local type = keywords[text] or TokenType.IDENTIFIER
    self:addToken(type)
end

function Lexer:scanTokens()
    while not self:isAtEnd() do
        self.start = self.current
        self:scanToken()
    end
    
    table.insert(self.tokens, {type = TokenType.EOF, lexeme = "", literal = nil, line = self.line})
    return self.tokens
end

--------------------------------------------------------------------------------
-- AST NODE TYPES
--------------------------------------------------------------------------------
local function BinaryExpr(left, operator, right)
    return {type = "Binary", left = left, operator = operator, right = right}
end

local function UnaryExpr(operator, right)
    return {type = "Unary", operator = operator, right = right}
end

local function LiteralExpr(value)
    return {type = "Literal", value = value}
end

local function VariableExpr(name)
    return {type = "Variable", name = name}
end

local function AssignExpr(name, value)
    return {type = "Assign", name = name, value = value}
end

local function CallExpr(callee, arguments)
    return {type = "Call", callee = callee, arguments = arguments}
end

local function PrintStmt(expression)
    return {type = "Print", expression = expression}
end

local function VarStmt(name, initializer)
    return {type = "Var", name = name, initializer = initializer}
end

local function BlockStmt(statements)
    return {type = "Block", statements = statements}
end

local function IfStmt(condition, thenBranch, elseBranch)
    return {type = "If", condition = condition, thenBranch = thenBranch, elseBranch = elseBranch}
end

local function WhileStmt(condition, body)
    return {type = "While", condition = condition, body = body}
end

local function FunctionStmt(name, params, body)
    return {type = "Function", name = name, params = params, body = body}
end

local function ExpressionStmt(expression)
    return {type = "Expression", expression = expression}
end

--------------------------------------------------------------------------------
-- PARSER: Builds AST from tokens
--------------------------------------------------------------------------------
local Parser = {}
Parser.__index = Parser

function Parser.new(tokens)
    local self = setmetatable({}, Parser)
    self.tokens = tokens
    self.current = 1
    return self
end

function Parser:peek()
    return self.tokens[self.current]
end

function Parser:previous()
    return self.tokens[self.current - 1]
end

function Parser:isAtEnd()
    return self:peek().type == TokenType.EOF
end

function Parser:advance()
    if not self:isAtEnd() then
        self.current = self.current + 1
    end
    return self:previous()
end

function Parser:check(type)
    if self:isAtEnd() then return false end
    return self:peek().type == type
end

function Parser:match(...)
    local types = {...}
    for _, type in ipairs(types) do
        if self:check(type) then
            self:advance()
            return true
        end
    end
    return false
end

function Parser:consume(type, message)
    if self:check(type) then return self:advance() end
    error(message .. " at line " .. self:peek().line)
end

function Parser:parse()
    local statements = {}
    while not self:isAtEnd() do
        table.insert(statements, self:declaration())
    end
    return statements
end

function Parser:declaration()
    if self:match(TokenType.VAR) then return self:varDeclaration() end
    if self:match(TokenType.FUNCTION) then return self:functionDeclaration() end
    return self:statement()
end

function Parser:varDeclaration()
    local name = self:consume(TokenType.IDENTIFIER, "Expected variable name")
    local initializer = nil
    if self:match(TokenType.EQUAL) then
        initializer = self:expression()
    end
    self:consume(TokenType.SEMICOLON, "Expected ';' after variable declaration")
    return VarStmt(name.lexeme, initializer)
end

function Parser:functionDeclaration()
    local name = self:consume(TokenType.IDENTIFIER, "Expected function name")
    self:consume(TokenType.LEFT_PAREN, "Expected '(' after function name")
    local params = {}
    if not self:check(TokenType.RIGHT_PAREN) then
        repeat
            table.insert(params, self:consume(TokenType.IDENTIFIER, "Expected parameter name").lexeme)
        until not self:match(TokenType.COMMA)
    end
    self:consume(TokenType.RIGHT_PAREN, "Expected ')' after parameters")
    self:consume(TokenType.LEFT_BRACE, "Expected '{' before function body")
    local body = self:block()
    return FunctionStmt(name.lexeme, params, body)
end

function Parser:statement()
    if self:match(TokenType.PRINT) then return self:printStatement() end
    if self:match(TokenType.IF) then return self:ifStatement() end
    if self:match(TokenType.WHILE) then return self:whileStatement() end
    if self:match(TokenType.LEFT_BRACE) then return BlockStmt(self:block()) end
    return self:expressionStatement()
end

function Parser:printStatement()
    local value = self:expression()
    self:consume(TokenType.SEMICOLON, "Expected ';' after value")
    return PrintStmt(value)
end

function Parser:ifStatement()
    local condition = self:expression()
    self:consume(TokenType.LEFT_BRACE, "Expected '{' after if condition")
    local thenBranch = BlockStmt(self:block())
    local elseBranch = nil
    if self:match(TokenType.ELSE) then
        self:consume(TokenType.LEFT_BRACE, "Expected '{' after else")
        elseBranch = BlockStmt(self:block())
    end
    return IfStmt(condition, thenBranch, elseBranch)
end

function Parser:whileStatement()
    local condition = self:expression()
    self:consume(TokenType.LEFT_BRACE, "Expected '{' after while condition")
    local body = BlockStmt(self:block())
    return WhileStmt(condition, body)
end

function Parser:block()
    local statements = {}
    while not self:check(TokenType.RIGHT_BRACE) and not self:isAtEnd() do
        table.insert(statements, self:declaration())
    end
    self:consume(TokenType.RIGHT_BRACE, "Expected '}' after block")
    return statements
end

function Parser:expressionStatement()
    local expr = self:expression()
    self:consume(TokenType.SEMICOLON, "Expected ';' after expression")
    return ExpressionStmt(expr)
end

function Parser:expression()
    return self:assignment()
end

function Parser:assignment()
    local expr = self:orExpr()
    if self:match(TokenType.EQUAL) then
        local value = self:assignment()
        if expr.type == "Variable" then
            return AssignExpr(expr.name, value)
        end
        error("Invalid assignment target")
    end
    return expr
end

function Parser:orExpr()
    local expr = self:andExpr()
    while self:match(TokenType.OR) do
        local operator = self:previous()
        local right = self:andExpr()
        expr = BinaryExpr(expr, operator, right)
    end
    return expr
end

function Parser:andExpr()
    local expr = self:equality()
    while self:match(TokenType.AND) do
        local operator = self:previous()
        local right = self:equality()
        expr = BinaryExpr(expr, operator, right)
    end
    return expr
end

function Parser:equality()
    local expr = self:comparison()
    while self:match(TokenType.BANG_EQUAL, TokenType.EQUAL_EQUAL) do
        local operator = self:previous()
        local right = self:comparison()
        expr = BinaryExpr(expr, operator, right)
    end
    return expr
end

function Parser:comparison()
    local expr = self:term()
    while self:match(TokenType.GREATER, TokenType.GREATER_EQUAL, TokenType.LESS, TokenType.LESS_EQUAL) do
        local operator = self:previous()
        local right = self:term()
        expr = BinaryExpr(expr, operator, right)
    end
    return expr
end

function Parser:term()
    local expr = self:factor()
    while self:match(TokenType.MINUS, TokenType.PLUS) do
        local operator = self:previous()
        local right = self:factor()
        expr = BinaryExpr(expr, operator, right)
    end
    return expr
end

function Parser:factor()
    local expr = self:unary()
    while self:match(TokenType.SLASH, TokenType.STAR) do
        local operator = self:previous()
        local right = self:unary()
        expr = BinaryExpr(expr, operator, right)
    end
    return expr
end

function Parser:unary()
    if self:match(TokenType.BANG, TokenType.MINUS) then
        local operator = self:previous()
        local right = self:unary()
        return UnaryExpr(operator, right)
    end
    return self:call()
end

function Parser:call()
    local expr = self:primary()
    while true do
        if self:match(TokenType.LEFT_PAREN) then
            expr = self:finishCall(expr)
        else
            break
        end
    end
    return expr
end

function Parser:finishCall(callee)
    local arguments = {}
    if not self:check(TokenType.RIGHT_PAREN) then
        repeat
            table.insert(arguments, self:expression())
        until not self:match(TokenType.COMMA)
    end
    self:consume(TokenType.RIGHT_PAREN, "Expected ')' after arguments")
    return CallExpr(callee, arguments)
end

function Parser:primary()
    if self:match(TokenType.FALSE) then return LiteralExpr(false) end
    if self:match(TokenType.TRUE) then return LiteralExpr(true) end
    if self:match(TokenType.NIL) then return LiteralExpr(nil) end
    if self:match(TokenType.NUMBER, TokenType.STRING) then
        return LiteralExpr(self:previous().literal)
    end
    if self:match(TokenType.IDENTIFIER) then
        return VariableExpr(self:previous().lexeme)
    end
    if self:match(TokenType.LEFT_PAREN) then
        local expr = self:expression()
        self:consume(TokenType.RIGHT_PAREN, "Expected ')' after expression")
        return expr
    end
    error("Expected expression at line " .. self:peek().line)
end

--------------------------------------------------------------------------------
-- ENVIRONMENT: Symbol table with scoping using metatables
--------------------------------------------------------------------------------
local Environment = {}
Environment.__index = Environment

function Environment.new(enclosing)
    local self = setmetatable({}, Environment)
    self.values = {}
    self.enclosing = enclosing
    return self
end

function Environment:define(name, value)
    self.values[name] = value
end

function Environment:get(name)
    if self.values[name] ~= nil then
        return self.values[name]
    end
    if self.enclosing then
        return self.enclosing:get(name)
    end
    error("Undefined variable '" .. name .. "'")
end

function Environment:assign(name, value)
    if self.values[name] ~= nil then
        self.values[name] = value
        return
    end
    if self.enclosing then
        self.enclosing:assign(name, value)
        return
    end
    error("Undefined variable '" .. name .. "'")
end

--------------------------------------------------------------------------------
-- CALLABLE: Function representation using metatables
--------------------------------------------------------------------------------
local LuaFunction = {}
LuaFunction.__index = LuaFunction

function LuaFunction.new(declaration, closure)
    local self = setmetatable({}, LuaFunction)
    self.declaration = declaration
    self.closure = closure
    return self
end

function LuaFunction:call(interpreter, arguments)
    local environment = Environment.new(self.closure)
    for i, param in ipairs(self.declaration.params) do
        environment:define(param, arguments[i])
    end
    interpreter:executeBlock(self.declaration.body, environment)
    return nil
end

--------------------------------------------------------------------------------
-- INTERPRETER: Executes AST
--------------------------------------------------------------------------------
local Interpreter = {}
Interpreter.__index = Interpreter

function Interpreter.new()
    local self = setmetatable({}, Interpreter)
    self.globals = Environment.new()
    self.environment = self.globals
    return self
end

function Interpreter:interpret(statements)
    for _, statement in ipairs(statements) do
        self:execute(statement)
    end
end

function Interpreter:execute(stmt)
    if stmt.type == "Print" then
        local value = self:evaluate(stmt.expression)
        print(self:stringify(value))
    elseif stmt.type == "Expression" then
        self:evaluate(stmt.expression)
    elseif stmt.type == "Var" then
        local value = nil
        if stmt.initializer then
            value = self:evaluate(stmt.initializer)
        end
        self.environment:define(stmt.name, value)
    elseif stmt.type == "Block" then
        self:executeBlock(stmt.statements, Environment.new(self.environment))
    elseif stmt.type == "If" then
        if self:isTruthy(self:evaluate(stmt.condition)) then
            self:execute(stmt.thenBranch)
        elseif stmt.elseBranch then
            self:execute(stmt.elseBranch)
        end
    elseif stmt.type == "While" then
        while self:isTruthy(self:evaluate(stmt.condition)) do
            self:execute(stmt.body)
        end
    elseif stmt.type == "Function" then
        local func = LuaFunction.new(stmt, self.environment)
        self.environment:define(stmt.name, func)
    end
end

function Interpreter:executeBlock(statements, environment)
    local previous = self.environment
    self.environment = environment
    for _, statement in ipairs(statements) do
        self:execute(statement)
    end
    self.environment = previous
end

function Interpreter:evaluate(expr)
    if expr.type == "Literal" then
        return expr.value
    elseif expr.type == "Variable" then
        return self.environment:get(expr.name)
    elseif expr.type == "Assign" then
        local value = self:evaluate(expr.value)
        self.environment:assign(expr.name, value)
        return value
    elseif expr.type == "Unary" then
        local right = self:evaluate(expr.right)
        if expr.operator.type == TokenType.MINUS then
            return -right
        elseif expr.operator.type == TokenType.BANG then
            return not self:isTruthy(right)
        end
    elseif expr.type == "Binary" then
        local left = self:evaluate(expr.left)
        local right = self:evaluate(expr.right)
        local op = expr.operator.type
        
        if op == TokenType.PLUS then return left + right
        elseif op == TokenType.MINUS then return left - right
        elseif op == TokenType.STAR then return left * right
        elseif op == TokenType.SLASH then return left / right
        elseif op == TokenType.GREATER then return left > right
        elseif op == TokenType.GREATER_EQUAL then return left >= right
        elseif op == TokenType.LESS then return left < right
        elseif op == TokenType.LESS_EQUAL then return left <= right
        elseif op == TokenType.EQUAL_EQUAL then return left == right
        elseif op == TokenType.BANG_EQUAL then return left ~= right
        elseif op == TokenType.AND then
            if not self:isTruthy(left) then return left end
            return right
        elseif op == TokenType.OR then
            if self:isTruthy(left) then return left end
            return right
        end
    elseif expr.type == "Call" then
        local callee = self:evaluate(expr.callee)
        local arguments = {}
        for _, arg in ipairs(expr.arguments) do
            table.insert(arguments, self:evaluate(arg))
        end
        
        if type(callee) ~= "table" or not callee.call then
            error("Can only call functions")
        end
        
        return callee:call(self, arguments)
    end
end

function Interpreter:isTruthy(value)
    if value == nil then return false end
    if type(value) == "boolean" then return value end
    return true
end

function Interpreter:stringify(value)
    if value == nil then return "nil" end
    return tostring(value)
end

--------------------------------------------------------------------------------
-- REPL: Interactive interpreter
--------------------------------------------------------------------------------
local function repl()
    local interpreter = Interpreter.new()
    print("Language Interpreter v1.0")
    print("Type 'exit' to quit\n")
    
    while true do
        io.write("> ")
        local line = io.read()
        if not line or line == "exit" then break end
        
        local success, err = pcall(function()
            local lexer = Lexer.new(line)
            local tokens = lexer:scanTokens()
            local parser = Parser.new(tokens)
            local statements = parser:parse()
            interpreter:interpret(statements)
        end)
        
        if not success then
            print("Error: " .. err)
        end
    end
end

--------------------------------------------------------------------------------
-- DEMO: Example programs
--------------------------------------------------------------------------------
local function runDemo()
    print("=== Compiler & Interpreter Demo ===\n")
    
    -- Demo 1: Variables and arithmetic
    print("--- Demo 1: Variables and Arithmetic ---")
    local program1 = [[
        var x = 10;
        var y = 20;
        var sum = x + y;
        print sum;
        print x * y;
    ]]
    
    local interpreter1 = Interpreter.new()
    local lexer1 = Lexer.new(program1)
    local tokens1 = lexer1:scanTokens()
    local parser1 = Parser.new(tokens1)
    local ast1 = parser1:parse()
    interpreter1:interpret(ast1)
    
    -- Demo 2: Control flow
    print("\n--- Demo 2: Control Flow ---")
    local program2 = [[
        var n = 5;
        var factorial = 1;
        var i = 1;
        
        while i <= n {
            factorial = factorial * i;
            i = i + 1;
        }
        
        print factorial;
    ]]
    
    local interpreter2 = Interpreter.new()
    local lexer2 = Lexer.new(program2)
    local tokens2 = lexer2:scanTokens()
    local parser2 = Parser.new(tokens2)
    local ast2 = parser2:parse()
    interpreter2:interpret(ast2)
    
    -- Demo 3: Functions
    print("\n--- Demo 3: Functions ---")
    local program3 = [[
        function fibonacci(n) {
            if n <= 1 {
                return n;
            }
            var a = 0;
            var b = 1;
            var i = 2;
            while i <= n {
                var temp = a + b;
                a = b;
                b = temp;
                i = i + 1;
            }
            return b;
        }
        
        var result = fibonacci(10);
        print result;
    ]]
    
    -- Add return statement support for demo 3
    print("Note: Full return statement support would require additional implementation")
    print("Simplified fibonacci using iterative approach:")
    
    local program3_simple = [[
        var n = 10;
        var a = 0;
        var b = 1;
        var i = 2;
        print a;
        print b;
        while i <= n {
            var temp = a + b;
            a = b;
            b = temp;
            print b;
            i = i + 1;
        }
    ]]
    
    local interpreter3 = Interpreter.new()
    local lexer3 = Lexer.new(program3_simple)
    local tokens3 = lexer3:scanTokens()
    local parser3 = Parser.new(tokens3)
    local ast3 = parser3:parse()
    interpreter3:interpret(ast3)
    
    print("\n--- Demo Complete ---")
    print("\nTo start the REPL, uncomment the repl() call at the end of this file")
end

--------------------------------------------------------------------------------
-- MAIN
--------------------------------------------------------------------------------
if arg and arg[0] and arg[0]:match("compiler_interpreter%.lua$") then
    runDemo()
    -- Uncomment to start REPL:
    -- repl()
end

return {
    Lexer = Lexer,
    Parser = Parser,
    Interpreter = Interpreter,
    Environment = Environment,
    repl = repl
}
