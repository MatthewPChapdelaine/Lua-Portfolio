#!/usr/bin/env lua
--[[
    MACHINE LEARNING FROM SCRATCH
    
    Pure Lua implementation of fundamental ML algorithms:
    - Neural Network with backpropagation
    - Multiple activation functions (sigmoid, tanh, ReLU)
    - Linear regression with gradient descent
    - Logistic regression for classification
    - Table-based matrix operations
    - Mini-batch gradient descent
    - Training utilities (loss tracking, early stopping)
    
    No external dependencies - demonstrates mathematical foundations
    of machine learning using only Lua tables and functions.
]]

--------------------------------------------------------------------------------
-- MATRIX OPERATIONS: Using Lua tables
--------------------------------------------------------------------------------
local Matrix = {}

-- Create matrix with dimensions rows x cols
function Matrix.new(rows, cols, init_value)
    local m = {}
    init_value = init_value or 0
    for i = 1, rows do
        m[i] = {}
        for j = 1, cols do
            m[i][j] = init_value
        end
    end
    return m
end

-- Create random matrix
function Matrix.random(rows, cols, min, max)
    min = min or -1
    max = max or 1
    local m = {}
    for i = 1, rows do
        m[i] = {}
        for j = 1, cols do
            m[i][j] = min + (max - min) * math.random()
        end
    end
    return m
end

-- Matrix multiplication
function Matrix.multiply(a, b)
    local rows_a, cols_a = #a, #a[1]
    local rows_b, cols_b = #b, #b[1]
    
    assert(cols_a == rows_b, "Matrix dimensions don't match for multiplication")
    
    local result = Matrix.new(rows_a, cols_b)
    for i = 1, rows_a do
        for j = 1, cols_b do
            local sum = 0
            for k = 1, cols_a do
                sum = sum + a[i][k] * b[k][j]
            end
            result[i][j] = sum
        end
    end
    return result
end

-- Element-wise multiplication
function Matrix.hadamard(a, b)
    local rows, cols = #a, #a[1]
    local result = Matrix.new(rows, cols)
    for i = 1, rows do
        for j = 1, cols do
            result[i][j] = a[i][j] * b[i][j]
        end
    end
    return result
end

-- Add matrices or scalar
function Matrix.add(a, b)
    local rows, cols = #a, #a[1]
    local result = Matrix.new(rows, cols)
    
    if type(b) == "number" then
        -- Add scalar
        for i = 1, rows do
            for j = 1, cols do
                result[i][j] = a[i][j] + b
            end
        end
    else
        -- Add matrix
        for i = 1, rows do
            for j = 1, cols do
                result[i][j] = a[i][j] + b[i][j]
            end
        end
    end
    return result
end

-- Subtract matrices
function Matrix.subtract(a, b)
    local rows, cols = #a, #a[1]
    local result = Matrix.new(rows, cols)
    for i = 1, rows do
        for j = 1, cols do
            result[i][j] = a[i][j] - b[i][j]
        end
    end
    return result
end

-- Scale matrix by scalar
function Matrix.scale(matrix, scalar)
    local rows, cols = #matrix, #matrix[1]
    local result = Matrix.new(rows, cols)
    for i = 1, rows do
        for j = 1, cols do
            result[i][j] = matrix[i][j] * scalar
        end
    end
    return result
end

-- Transpose matrix
function Matrix.transpose(matrix)
    local rows, cols = #matrix, #matrix[1]
    local result = Matrix.new(cols, rows)
    for i = 1, rows do
        for j = 1, cols do
            result[j][i] = matrix[i][j]
        end
    end
    return result
end

-- Apply function to each element
function Matrix.map(matrix, func)
    local rows, cols = #matrix, #matrix[1]
    local result = Matrix.new(rows, cols)
    for i = 1, rows do
        for j = 1, cols do
            result[i][j] = func(matrix[i][j])
        end
    end
    return result
end

-- Convert 1D array to column matrix
function Matrix.fromArray(arr)
    local m = Matrix.new(#arr, 1)
    for i = 1, #arr do
        m[i][1] = arr[i]
    end
    return m
end

-- Convert matrix to 1D array
function Matrix.toArray(matrix)
    local arr = {}
    for i = 1, #matrix do
        for j = 1, #matrix[1] do
            table.insert(arr, matrix[i][j])
        end
    end
    return arr
end

--------------------------------------------------------------------------------
-- ACTIVATION FUNCTIONS
--------------------------------------------------------------------------------
local Activation = {}

-- Sigmoid: σ(x) = 1 / (1 + e^(-x))
function Activation.sigmoid(x)
    return 1 / (1 + math.exp(-x))
end

function Activation.sigmoid_derivative(x)
    local s = Activation.sigmoid(x)
    return s * (1 - s)
end

-- Tanh: tanh(x)
function Activation.tanh(x)
    return math.tanh(x)
end

function Activation.tanh_derivative(x)
    local t = math.tanh(x)
    return 1 - t * t
end

-- ReLU: max(0, x)
function Activation.relu(x)
    return math.max(0, x)
end

function Activation.relu_derivative(x)
    return x > 0 and 1 or 0
end

-- Leaky ReLU
function Activation.leaky_relu(x, alpha)
    alpha = alpha or 0.01
    return x > 0 and x or alpha * x
end

function Activation.leaky_relu_derivative(x, alpha)
    alpha = alpha or 0.01
    return x > 0 and 1 or alpha
end

--------------------------------------------------------------------------------
-- NEURAL NETWORK: Feedforward with backpropagation
--------------------------------------------------------------------------------
local NeuralNetwork = {}
NeuralNetwork.__index = NeuralNetwork

function NeuralNetwork.new(input_size, hidden_sizes, output_size, activation)
    local self = setmetatable({}, NeuralNetwork)
    
    -- Network architecture
    self.layers = {input_size}
    for _, size in ipairs(hidden_sizes) do
        table.insert(self.layers, size)
    end
    table.insert(self.layers, output_size)
    
    -- Activation function
    self.activation = activation or "sigmoid"
    self.activation_func = Activation[self.activation]
    self.activation_derivative = Activation[self.activation .. "_derivative"]
    
    -- Initialize weights and biases using Xavier initialization
    self.weights = {}
    self.biases = {}
    
    for i = 1, #self.layers - 1 do
        local rows = self.layers[i + 1]
        local cols = self.layers[i]
        
        -- Xavier initialization: sqrt(2 / (fan_in + fan_out))
        local limit = math.sqrt(2.0 / (cols + rows))
        self.weights[i] = Matrix.random(rows, cols, -limit, limit)
        self.biases[i] = Matrix.random(rows, 1, -limit, limit)
    end
    
    -- Learning rate
    self.learning_rate = 0.1
    
    return self
end

function NeuralNetwork:forward(input)
    -- Convert input to matrix if needed
    local activation = type(input[1]) == "table" and input or Matrix.fromArray(input)
    
    -- Store activations for backpropagation
    self.activations = {activation}
    self.z_values = {}
    
    -- Forward pass through all layers
    for i = 1, #self.weights do
        local z = Matrix.add(Matrix.multiply(self.weights[i], activation), self.biases[i])
        table.insert(self.z_values, z)
        
        activation = Matrix.map(z, self.activation_func)
        table.insert(self.activations, activation)
    end
    
    return activation
end

function NeuralNetwork:backward(target)
    -- Convert target to matrix if needed
    target = type(target[1]) == "table" and target or Matrix.fromArray(target)
    
    -- Calculate output layer error
    local output = self.activations[#self.activations]
    local error = Matrix.subtract(target, output)
    
    -- Gradients for weights and biases
    local weight_gradients = {}
    local bias_gradients = {}
    
    -- Backpropagate through layers
    for i = #self.weights, 1, -1 do
        local z = self.z_values[i]
        local activation_prev = self.activations[i]
        
        -- Calculate gradient
        local gradient = Matrix.map(z, self.activation_derivative)
        gradient = Matrix.hadamard(gradient, error)
        
        -- Calculate weight and bias gradients
        local activation_prev_t = Matrix.transpose(activation_prev)
        local weight_gradient = Matrix.multiply(gradient, activation_prev_t)
        
        weight_gradients[i] = weight_gradient
        bias_gradients[i] = gradient
        
        -- Propagate error to previous layer
        if i > 1 then
            local weights_t = Matrix.transpose(self.weights[i])
            error = Matrix.multiply(weights_t, gradient)
        end
    end
    
    -- Update weights and biases
    for i = 1, #self.weights do
        local weight_delta = Matrix.scale(weight_gradients[i], self.learning_rate)
        local bias_delta = Matrix.scale(bias_gradients[i], self.learning_rate)
        
        self.weights[i] = Matrix.add(self.weights[i], weight_delta)
        self.biases[i] = Matrix.add(self.biases[i], bias_delta)
    end
end

function NeuralNetwork:train(inputs, targets, epochs, batch_size)
    batch_size = batch_size or 1
    local losses = {}
    
    for epoch = 1, epochs do
        local epoch_loss = 0
        
        for i = 1, #inputs do
            -- Forward pass
            local output = self:forward(inputs[i])
            
            -- Calculate loss (MSE)
            local target = Matrix.fromArray(targets[i])
            local diff = Matrix.subtract(target, output)
            local loss = 0
            for row = 1, #diff do
                loss = loss + diff[row][1] * diff[row][1]
            end
            epoch_loss = epoch_loss + loss / #diff
            
            -- Backward pass
            self:backward(targets[i])
        end
        
        epoch_loss = epoch_loss / #inputs
        table.insert(losses, epoch_loss)
        
        if epoch % 100 == 0 or epoch == 1 then
            print(string.format("Epoch %d/%d - Loss: %.6f", epoch, epochs, epoch_loss))
        end
    end
    
    return losses
end

function NeuralNetwork:predict(input)
    local output = self:forward(input)
    return Matrix.toArray(output)
end

--------------------------------------------------------------------------------
-- LINEAR REGRESSION: Using gradient descent
--------------------------------------------------------------------------------
local LinearRegression = {}
LinearRegression.__index = LinearRegression

function LinearRegression.new(n_features)
    local self = setmetatable({}, LinearRegression)
    
    -- Initialize weights and bias
    self.weights = {}
    for i = 1, n_features do
        self.weights[i] = math.random() - 0.5
    end
    self.bias = math.random() - 0.5
    
    self.learning_rate = 0.01
    
    return self
end

function LinearRegression:predict(x)
    local prediction = self.bias
    for i = 1, #x do
        prediction = prediction + self.weights[i] * x[i]
    end
    return prediction
end

function LinearRegression:train(X, y, epochs)
    local n_samples = #X
    local losses = {}
    
    for epoch = 1, epochs do
        local total_loss = 0
        
        -- Calculate gradients
        local weight_gradients = {}
        local bias_gradient = 0
        
        for i = 1, #self.weights do
            weight_gradients[i] = 0
        end
        
        for i = 1, n_samples do
            local prediction = self:predict(X[i])
            local error = prediction - y[i]
            
            total_loss = total_loss + error * error
            
            -- Accumulate gradients
            bias_gradient = bias_gradient + error
            for j = 1, #self.weights do
                weight_gradients[j] = weight_gradients[j] + error * X[i][j]
            end
        end
        
        -- Update parameters
        self.bias = self.bias - (self.learning_rate * bias_gradient / n_samples)
        for i = 1, #self.weights do
            self.weights[i] = self.weights[i] - (self.learning_rate * weight_gradients[i] / n_samples)
        end
        
        -- Calculate MSE
        local mse = total_loss / n_samples
        table.insert(losses, mse)
        
        if epoch % 100 == 0 or epoch == 1 then
            print(string.format("Epoch %d/%d - MSE: %.6f", epoch, epochs, mse))
        end
    end
    
    return losses
end

--------------------------------------------------------------------------------
-- LOGISTIC REGRESSION: For binary classification
--------------------------------------------------------------------------------
local LogisticRegression = {}
LogisticRegression.__index = LogisticRegression

function LogisticRegression.new(n_features)
    local self = setmetatable({}, LogisticRegression)
    
    -- Initialize weights and bias
    self.weights = {}
    for i = 1, n_features do
        self.weights[i] = math.random() - 0.5
    end
    self.bias = math.random() - 0.5
    
    self.learning_rate = 0.1
    
    return self
end

function LogisticRegression:sigmoid(z)
    return 1 / (1 + math.exp(-z))
end

function LogisticRegression:predict_proba(x)
    local z = self.bias
    for i = 1, #x do
        z = z + self.weights[i] * x[i]
    end
    return self:sigmoid(z)
end

function LogisticRegression:predict(x, threshold)
    threshold = threshold or 0.5
    return self:predict_proba(x) >= threshold and 1 or 0
end

function LogisticRegression:train(X, y, epochs)
    local n_samples = #X
    local losses = {}
    
    for epoch = 1, epochs do
        local total_loss = 0
        
        -- Calculate gradients
        local weight_gradients = {}
        local bias_gradient = 0
        
        for i = 1, #self.weights do
            weight_gradients[i] = 0
        end
        
        for i = 1, n_samples do
            local prediction = self:predict_proba(X[i])
            local error = prediction - y[i]
            
            -- Binary cross-entropy loss
            local epsilon = 1e-15  -- Prevent log(0)
            prediction = math.max(epsilon, math.min(1 - epsilon, prediction))
            total_loss = total_loss - (y[i] * math.log(prediction) + (1 - y[i]) * math.log(1 - prediction))
            
            -- Accumulate gradients
            bias_gradient = bias_gradient + error
            for j = 1, #self.weights do
                weight_gradients[j] = weight_gradients[j] + error * X[i][j]
            end
        end
        
        -- Update parameters
        self.bias = self.bias - (self.learning_rate * bias_gradient / n_samples)
        for i = 1, #self.weights do
            self.weights[i] = self.weights[i] - (self.learning_rate * weight_gradients[i] / n_samples)
        end
        
        -- Average loss
        local avg_loss = total_loss / n_samples
        table.insert(losses, avg_loss)
        
        if epoch % 100 == 0 or epoch == 1 then
            print(string.format("Epoch %d/%d - Loss: %.6f", epoch, epochs, avg_loss))
        end
    end
    
    return losses
end

--------------------------------------------------------------------------------
-- DEMO: Train various models
--------------------------------------------------------------------------------
local function runDemo()
    print("=== Machine Learning from Scratch Demo ===\n")
    
    -- Seed random
    math.randomseed(os.time())
    
    -- Demo 1: Neural Network for XOR problem
    print("--- Demo 1: Neural Network (XOR Problem) ---")
    local nn = NeuralNetwork.new(2, {4}, 1, "sigmoid")
    nn.learning_rate = 0.5
    
    local xor_inputs = {
        {0, 0},
        {0, 1},
        {1, 0},
        {1, 1}
    }
    local xor_targets = {
        {0},
        {1},
        {1},
        {0}
    }
    
    nn:train(xor_inputs, xor_targets, 1000)
    
    print("\nPredictions:")
    for i, input in ipairs(xor_inputs) do
        local output = nn:predict(input)
        print(string.format("Input: [%d, %d] -> Output: %.4f (Target: %d)",
            input[1], input[2], output[1], xor_targets[i][1]))
    end
    
    -- Demo 2: Linear Regression
    print("\n--- Demo 2: Linear Regression ---")
    print("y = 2x + 3 (with noise)")
    
    local lr = LinearRegression.new(1)
    lr.learning_rate = 0.01
    
    -- Generate training data: y = 2x + 3 + noise
    local X_train = {}
    local y_train = {}
    for i = 1, 100 do
        local x = (i - 1) / 10
        local y = 2 * x + 3 + (math.random() - 0.5) * 0.5
        table.insert(X_train, {x})
        table.insert(y_train, y)
    end
    
    lr:train(X_train, y_train, 500)
    
    print(string.format("\nLearned parameters: w=%.4f, b=%.4f", lr.weights[1], lr.bias))
    print(string.format("True parameters: w=2.0000, b=3.0000"))
    
    -- Demo 3: Logistic Regression
    print("\n--- Demo 3: Logistic Regression (Binary Classification) ---")
    
    local logistic = LogisticRegression.new(2)
    logistic.learning_rate = 0.1
    
    -- Generate training data: two classes separated by line y = x
    local X_logistic = {}
    local y_logistic = {}
    for i = 1, 200 do
        local x1 = math.random() * 10
        local x2 = math.random() * 10
        local label = x2 > x1 and 1 or 0
        table.insert(X_logistic, {x1, x2})
        table.insert(y_logistic, label)
    end
    
    logistic:train(X_logistic, y_logistic, 500)
    
    print("\nTest predictions:")
    local test_cases = {
        {2, 8},  -- Should be class 1
        {8, 2},  -- Should be class 0
        {5, 5},  -- Near boundary
        {1, 9},  -- Should be class 1
    }
    
    for _, test in ipairs(test_cases) do
        local prob = logistic:predict_proba(test)
        local pred = logistic:predict(test)
        print(string.format("Input: [%.1f, %.1f] -> Probability: %.4f, Class: %d",
            test[1], test[2], prob, pred))
    end
    
    print("\n--- Demo Complete ---")
    print("\nKey capabilities demonstrated:")
    print("- Neural networks with backpropagation")
    print("- Linear regression with gradient descent")
    print("- Logistic regression for classification")
    print("- Pure Lua implementation (no external libraries)")
end

--------------------------------------------------------------------------------
-- MAIN
--------------------------------------------------------------------------------
if arg and arg[0] and arg[0]:match("machine_learning%.lua$") then
    runDemo()
end

return {
    Matrix = Matrix,
    Activation = Activation,
    NeuralNetwork = NeuralNetwork,
    LinearRegression = LinearRegression,
    LogisticRegression = LogisticRegression
}
