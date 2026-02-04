#!/usr/bin/env lua
--[[
  lexer_parser.lua
  
  Expression Lexer and Parser with AST Evaluation
  
  Features:
  - Tokenization (lexer)
  - Recursive descent parser
  - Abstract Syntax Tree (AST) construction
  - AST evaluation
  - Support for operators: +, -, *, /, ^, ()
  - Variable support
  - Error handling with line/column info
  
  Grammar:
    expression  := term (('+' | '-') term)*
    term        := factor (('*' | '/') factor)*
    factor      := power ('^' power)*
    power       := number | identifier | '(' expression ')'
  
  Usage:
    lua lexer_parser.lua
    lua lexer_parser.lua "2 + 3 * 4"
    lua lexer_parser.lua "x = 5; y = 10; x + y"
--]]

-- ============================================================================
-- TOKEN TYPES
-- ============================================================================

local TokenType = {
  NUMBER = "NUMBER",
  IDENTIFIER = "IDENTIFIER",
  PLUS = "PLUS",
  MINUS = "MINUS",
  MULTIPLY = "MULTIPLY",
  DIVIDE = "DIVIDE",
  POWER = "POWER",
  LPAREN = "LPAREN",
  RPAREN = "RPAREN",
  ASSIGN = "ASSIGN",
  SEMICOLON = "SEMICOLON",
  EOF = "EOF"
}

-- ============================================================================
-- LEXER
-- ============================================================================

local Lexer = {}
Lexer.__index = Lexer

function Lexer:new(input)
  local self = setmetatable({}, Lexer)
  self.input = input
  self.pos = 1
  self.line = 1
  self.column = 1
  return self
end

function Lexer:current()
  if self.pos > #self.input then
    return nil
  end
  return self.input:sub(self.pos, self.pos)
end

function Lexer:advance()
  local char = self:current()
  self.pos = self.pos + 1
  
  if char == "\n" then
    self.line = self.line + 1
    self.column = 1
  else
    self.column = self.column + 1
  end
  
  return char
end

function Lexer:skipWhitespace()
  while self:current() and self:current():match("%s") do
    self:advance()
  end
end

function Lexer:readNumber()
  local num = ""
  
  while self:current() and (self:current():match("%d") or self:current() == ".") do
    num = num .. self:advance()
  end
  
  return tonumber(num)
end

function Lexer:readIdentifier()
  local id = ""
  
  while self:current() and self:current():match("[%w_]") do
    id = id .. self:advance()
  end
  
  return id
end

function Lexer:nextToken()
  self:skipWhitespace()
  
  if not self:current() then
    return {type = TokenType.EOF, value = nil, line = self.line, column = self.column}
  end
  
  local char = self:current()
  local line = self.line
  local column = self.column
  
  -- Numbers
  if char:match("%d") then
    local num = self:readNumber()
    return {type = TokenType.NUMBER, value = num, line = line, column = column}
  end
  
  -- Identifiers
  if char:match("[%a_]") then
    local id = self:readIdentifier()
    return {type = TokenType.IDENTIFIER, value = id, line = line, column = column}
  end
  
  -- Operators and punctuation
  self:advance()
  
  if char == "+" then
    return {type = TokenType.PLUS, value = "+", line = line, column = column}
  elseif char == "-" then
    return {type = TokenType.MINUS, value = "-", line = line, column = column}
  elseif char == "*" then
    return {type = TokenType.MULTIPLY, value = "*", line = line, column = column}
  elseif char == "/" then
    return {type = TokenType.DIVIDE, value = "/", line = line, column = column}
  elseif char == "^" then
    return {type = TokenType.POWER, value = "^", line = line, column = column}
  elseif char == "(" then
    return {type = TokenType.LPAREN, value = "(", line = line, column = column}
  elseif char == ")" then
    return {type = TokenType.RPAREN, value = ")", line = line, column = column}
  elseif char == "=" then
    return {type = TokenType.ASSIGN, value = "=", line = line, column = column}
  elseif char == ";" then
    return {type = TokenType.SEMICOLON, value = ";", line = line, column = column}
  else
    error(string.format("Unexpected character '%s' at line %d, column %d", char, line, column))
  end
end

function Lexer:tokenize()
  local tokens = {}
  
  while true do
    local token = self:nextToken()
    table.insert(tokens, token)
    
    if token.type == TokenType.EOF then
      break
    end
  end
  
  return tokens
end

-- ============================================================================
-- AST NODE TYPES
-- ============================================================================

local ASTNode = {}

function ASTNode.Number(value)
  return {type = "Number", value = value}
end

function ASTNode.Identifier(name)
  return {type = "Identifier", name = name}
end

function ASTNode.BinaryOp(op, left, right)
  return {type = "BinaryOp", op = op, left = left, right = right}
end

function ASTNode.Assignment(name, value)
  return {type = "Assignment", name = name, value = value}
end

function ASTNode.Program(statements)
  return {type = "Program", statements = statements}
end

-- ============================================================================
-- PARSER
-- ============================================================================

local Parser = {}
Parser.__index = Parser

function Parser:new(tokens)
  local self = setmetatable({}, Parser)
  self.tokens = tokens
  self.pos = 1
  return self
end

function Parser:current()
  return self.tokens[self.pos]
end

function Parser:advance()
  self.pos = self.pos + 1
  return self.tokens[self.pos - 1]
end

function Parser:expect(token_type)
  local token = self:current()
  
  if token.type ~= token_type then
    error(string.format("Expected %s but got %s at line %d, column %d", 
      token_type, token.type, token.line, token.column))
  end
  
  return self:advance()
end

function Parser:parse()
  local statements = {}
  
  while self:current().type ~= TokenType.EOF do
    table.insert(statements, self:parseStatement())
  end
  
  return ASTNode.Program(statements)
end

function Parser:parseStatement()
  -- Check for assignment
  if self:current().type == TokenType.IDENTIFIER then
    local next_token = self.tokens[self.pos + 1]
    
    if next_token and next_token.type == TokenType.ASSIGN then
      local name = self:advance().value
      self:expect(TokenType.ASSIGN)
      local value = self:parseExpression()
      
      if self:current().type == TokenType.SEMICOLON then
        self:advance()
      end
      
      return ASTNode.Assignment(name, value)
    end
  end
  
  local expr = self:parseExpression()
  
  if self:current().type == TokenType.SEMICOLON then
    self:advance()
  end
  
  return expr
end

function Parser:parseExpression()
  local left = self:parseTerm()
  
  while self:current().type == TokenType.PLUS or self:current().type == TokenType.MINUS do
    local op = self:advance().value
    local right = self:parseTerm()
    left = ASTNode.BinaryOp(op, left, right)
  end
  
  return left
end

function Parser:parseTerm()
  local left = self:parseFactor()
  
  while self:current().type == TokenType.MULTIPLY or self:current().type == TokenType.DIVIDE do
    local op = self:advance().value
    local right = self:parseFactor()
    left = ASTNode.BinaryOp(op, left, right)
  end
  
  return left
end

function Parser:parseFactor()
  local left = self:parsePower()
  
  while self:current().type == TokenType.POWER do
    local op = self:advance().value
    local right = self:parsePower()
    left = ASTNode.BinaryOp(op, left, right)
  end
  
  return left
end

function Parser:parsePower()
  local token = self:current()
  
  -- Number
  if token.type == TokenType.NUMBER then
    self:advance()
    return ASTNode.Number(token.value)
  end
  
  -- Identifier
  if token.type == TokenType.IDENTIFIER then
    self:advance()
    return ASTNode.Identifier(token.value)
  end
  
  -- Parenthesized expression
  if token.type == TokenType.LPAREN then
    self:advance()
    local expr = self:parseExpression()
    self:expect(TokenType.RPAREN)
    return expr
  end
  
  error(string.format("Unexpected token %s at line %d, column %d", 
    token.type, token.line, token.column))
end

-- ============================================================================
-- EVALUATOR
-- ============================================================================

local Evaluator = {}
Evaluator.__index = Evaluator

function Evaluator:new()
  local self = setmetatable({}, Evaluator)
  self.variables = {}
  return self
end

function Evaluator:eval(node)
  if node.type == "Number" then
    return node.value
    
  elseif node.type == "Identifier" then
    local value = self.variables[node.name]
    if value == nil then
      error("Undefined variable: " .. node.name)
    end
    return value
    
  elseif node.type == "BinaryOp" then
    local left = self:eval(node.left)
    local right = self:eval(node.right)
    
    if node.op == "+" then
      return left + right
    elseif node.op == "-" then
      return left - right
    elseif node.op == "*" then
      return left * right
    elseif node.op == "/" then
      if right == 0 then
        error("Division by zero")
      end
      return left / right
    elseif node.op == "^" then
      return left ^ right
    else
      error("Unknown operator: " .. node.op)
    end
    
  elseif node.type == "Assignment" then
    local value = self:eval(node.value)
    self.variables[node.name] = value
    return value
    
  elseif node.type == "Program" then
    local result = nil
    for _, statement in ipairs(node.statements) do
      result = self:eval(statement)
    end
    return result
    
  else
    error("Unknown node type: " .. node.type)
  end
end

-- ============================================================================
-- AST PRINTER (for debugging)
-- ============================================================================

local function printAST(node, indent)
  indent = indent or 0
  local prefix = string.rep("  ", indent)
  
  if node.type == "Number" then
    print(prefix .. "Number: " .. node.value)
    
  elseif node.type == "Identifier" then
    print(prefix .. "Identifier: " .. node.name)
    
  elseif node.type == "BinaryOp" then
    print(prefix .. "BinaryOp: " .. node.op)
    printAST(node.left, indent + 1)
    printAST(node.right, indent + 1)
    
  elseif node.type == "Assignment" then
    print(prefix .. "Assignment: " .. node.name)
    printAST(node.value, indent + 1)
    
  elseif node.type == "Program" then
    print(prefix .. "Program:")
    for _, statement in ipairs(node.statements) do
      printAST(statement, indent + 1)
    end
  end
end

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

local function evaluate(input)
  -- Tokenize
  local lexer = Lexer:new(input)
  local tokens = lexer:tokenize()
  
  -- Parse
  local parser = Parser:new(tokens)
  local ast = parser:parse()
  
  -- Evaluate
  local evaluator = Evaluator:new()
  local result = evaluator:eval(ast)
  
  return result, ast, evaluator.variables
end

-- ============================================================================
-- DEMO
-- ============================================================================

local function runDemo()
  print("=== Lexer & Parser Demo ===\n")
  
  local test_cases = {
    "2 + 3",
    "2 + 3 * 4",
    "(2 + 3) * 4",
    "10 - 5 + 3",
    "100 / 10 / 2",
    "2 ^ 3 ^ 2",
    "x = 5",
    "x = 5; y = 10; x + y",
    "a = 2; b = 3; c = a * b + 4",
    "radius = 5; area = 3.14159 * radius ^ 2"
  }
  
  for i, input in ipairs(test_cases) do
    print(string.format("%d. Input: %s", i, input))
    print(string.rep("-", 60))
    
    local ok, result, ast, vars = pcall(function()
      return evaluate(input)
    end)
    
    if ok then
      print("Result: " .. tostring(result))
      
      if vars and next(vars) then
        print("Variables:")
        for name, value in pairs(vars) do
          print(string.format("  %s = %s", name, value))
        end
      end
    else
      print("Error: " .. tostring(result))
    end
    
    print()
  end
  
  -- Show AST for a complex expression
  print("AST Visualization for: (2 + 3) * 4 - 5")
  print(string.rep("-", 60))
  local lexer = Lexer:new("(2 + 3) * 4 - 5")
  local tokens = lexer:tokenize()
  local parser = Parser:new(tokens)
  local ast = parser:parse()
  printAST(ast)
  print()
  
  -- Tokenization example
  print("Tokenization Example: 2 + 3 * x")
  print(string.rep("-", 60))
  local lex = Lexer:new("2 + 3 * x")
  local toks = lex:tokenize()
  
  for i, token in ipairs(toks) do
    print(string.format("%d. %s: %s", i, token.type, tostring(token.value)))
  end
  print()
  
  -- Error handling
  print("Error Handling Examples")
  print(string.rep("-", 60))
  
  local error_cases = {
    "2 +",
    "2 * * 3",
    "x + y",
    "2 / 0"
  }
  
  for _, input in ipairs(error_cases) do
    print("Input: " .. input)
    local ok, err = pcall(function()
      evaluate(input)
    end)
    
    if not ok then
      print("Error: " .. tostring(err))
    end
    print()
  end
end

-- ============================================================================
-- MAIN
-- ============================================================================

local function main()
  if arg[1] then
    local input = table.concat(arg, " ")
    
    print("Input: " .. input)
    print()
    
    local ok, result = pcall(function()
      return evaluate(input)
    end)
    
    if ok then
      print("Result: " .. tostring(result))
    else
      print("Error: " .. tostring(result))
    end
  else
    runDemo()
  end
  
  print("\n=== Demo Complete ===")
  print("\nFeatures:")
  print("  ✓ Lexical analysis (tokenization)")
  print("  ✓ Syntax analysis (parsing)")
  print("  ✓ AST construction")
  print("  ✓ Expression evaluation")
  print("  ✓ Variable assignment")
  print("  ✓ Operator precedence")
  print("  ✓ Error handling")
  print("\nSupported operators: + - * / ^ ( )")
  print("Supported features: numbers, variables, assignment (=)")
end

main()
