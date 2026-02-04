#!/usr/bin/env lua
--[[
    REAL-TIME STREAM PROCESSING SYSTEM
    
    A sophisticated stream processing engine featuring:
    - Event stream abstraction with producers and consumers
    - Window operations (tumbling, sliding, session)
    - Aggregation functions (sum, count, avg, min, max)
    - Transformations (map, filter, flatMap)
    - Backpressure handling with buffering
    - Watermarks for handling late data
    - State management for stateful operations
    - Multi-stage processing pipelines
    - Time-based event ordering
    
    Architecture:
    - Stream: Core abstraction for event sequences
    - Window: Time-based or count-based grouping
    - Operator: Transformation or aggregation
    - Buffer: Backpressure management
    - Watermark: Out-of-order event handling
]]

local socket = require("socket")

--------------------------------------------------------------------------------
-- EVENT: Basic unit of data in the stream
--------------------------------------------------------------------------------
local Event = {}
Event.__index = Event

function Event.new(data, timestamp, key)
    local self = setmetatable({}, Event)
    self.data = data
    self.timestamp = timestamp or socket.gettime()
    self.key = key  -- For partitioning/grouping
    return self
end

--------------------------------------------------------------------------------
-- WINDOW: Time-based or count-based grouping
--------------------------------------------------------------------------------
local WindowType = {
    TUMBLING = "TUMBLING",
    SLIDING = "SLIDING",
    SESSION = "SESSION"
}

local Window = {}
Window.__index = Window

function Window.tumbling(size_ms)
    local self = setmetatable({}, Window)
    self.type = WindowType.TUMBLING
    self.size = size_ms / 1000  -- Convert to seconds
    self.windows = {}  -- window_start -> events
    return self
end

function Window.sliding(size_ms, slide_ms)
    local self = setmetatable({}, Window)
    self.type = WindowType.SLIDING
    self.size = size_ms / 1000
    self.slide = slide_ms / 1000
    self.windows = {}
    return self
end

function Window.session(gap_ms)
    local self = setmetatable({}, Window)
    self.type = WindowType.SESSION
    self.gap = gap_ms / 1000
    self.sessions = {}  -- key -> {start, end, events}
    return self
end

function Window:add(event)
    if self.type == WindowType.TUMBLING then
        local window_start = math.floor(event.timestamp / self.size) * self.size
        
        if not self.windows[window_start] then
            self.windows[window_start] = {
                start_time = window_start,
                end_time = window_start + self.size,
                events = {}
            }
        end
        
        table.insert(self.windows[window_start].events, event)
        
    elseif self.type == WindowType.SLIDING then
        -- Event may belong to multiple windows
        local first_window = math.floor((event.timestamp - self.size) / self.slide) * self.slide
        local last_window = math.floor(event.timestamp / self.slide) * self.slide
        
        for window_start = first_window, last_window, self.slide do
            if window_start >= 0 and event.timestamp >= window_start and 
               event.timestamp < window_start + self.size then
                
                if not self.windows[window_start] then
                    self.windows[window_start] = {
                        start_time = window_start,
                        end_time = window_start + self.size,
                        events = {}
                    }
                end
                
                table.insert(self.windows[window_start].events, event)
            end
        end
        
    elseif self.type == WindowType.SESSION then
        local key = event.key or "default"
        local session = self.sessions[key]
        
        if not session or event.timestamp > session.end_time + self.gap then
            -- Start new session
            self.sessions[key] = {
                start_time = event.timestamp,
                end_time = event.timestamp,
                events = {event}
            }
        else
            -- Extend existing session
            session.end_time = event.timestamp
            table.insert(session.events, event)
        end
    end
end

function Window:getCompletedWindows(current_time, watermark)
    local completed = {}
    watermark = watermark or current_time
    
    if self.type == WindowType.TUMBLING or self.type == WindowType.SLIDING then
        for window_start, window in pairs(self.windows) do
            if window.end_time <= watermark then
                table.insert(completed, window)
                self.windows[window_start] = nil
            end
        end
    elseif self.type == WindowType.SESSION then
        for key, session in pairs(self.sessions) do
            if session.end_time + self.gap <= watermark then
                table.insert(completed, session)
                self.sessions[key] = nil
            end
        end
    end
    
    return completed
end

--------------------------------------------------------------------------------
-- STREAM BUFFER: Backpressure handling
--------------------------------------------------------------------------------
local StreamBuffer = {}
StreamBuffer.__index = StreamBuffer

function StreamBuffer.new(capacity)
    local self = setmetatable({}, StreamBuffer)
    self.capacity = capacity or 1000
    self.buffer = {}
    self.dropped = 0
    return self
end

function StreamBuffer:push(event)
    if #self.buffer >= self.capacity then
        -- Drop oldest event (or could implement other strategies)
        table.remove(self.buffer, 1)
        self.dropped = self.dropped + 1
        return false
    end
    
    table.insert(self.buffer, event)
    return true
end

function StreamBuffer:pop()
    if #self.buffer == 0 then
        return nil
    end
    return table.remove(self.buffer, 1)
end

function StreamBuffer:size()
    return #self.buffer
end

function StreamBuffer:isFull()
    return #self.buffer >= self.capacity
end

function StreamBuffer:isEmpty()
    return #self.buffer == 0
end

--------------------------------------------------------------------------------
-- STREAM OPERATORS: Transformations and aggregations
--------------------------------------------------------------------------------
local Operator = {}

-- Map: Transform each event
function Operator.map(func)
    return {
        type = "map",
        process = function(event)
            return {Event.new(func(event.data), event.timestamp, event.key)}
        end
    }
end

-- Filter: Keep events matching predicate
function Operator.filter(predicate)
    return {
        type = "filter",
        process = function(event)
            if predicate(event.data) then
                return {event}
            end
            return {}
        end
    }
end

-- FlatMap: Transform one event into multiple
function Operator.flatMap(func)
    return {
        type = "flatMap",
        process = function(event)
            local results = func(event.data)
            local events = {}
            for _, data in ipairs(results) do
                table.insert(events, Event.new(data, event.timestamp, event.key))
            end
            return events
        end
    }
end

-- Aggregation operators
local Aggregator = {}

function Aggregator.sum(field)
    return {
        type = "sum",
        process = function(events)
            local total = 0
            for _, event in ipairs(events) do
                local value = field and event.data[field] or event.data
                total = total + (tonumber(value) or 0)
            end
            return total
        end
    }
end

function Aggregator.count()
    return {
        type = "count",
        process = function(events)
            return #events
        end
    }
end

function Aggregator.average(field)
    return {
        type = "average",
        process = function(events)
            if #events == 0 then return 0 end
            local total = 0
            for _, event in ipairs(events) do
                local value = field and event.data[field] or event.data
                total = total + (tonumber(value) or 0)
            end
            return total / #events
        end
    }
end

function Aggregator.min(field)
    return {
        type = "min",
        process = function(events)
            if #events == 0 then return nil end
            local min_val = math.huge
            for _, event in ipairs(events) do
                local value = field and event.data[field] or event.data
                min_val = math.min(min_val, tonumber(value) or math.huge)
            end
            return min_val
        end
    }
end

function Aggregator.max(field)
    return {
        type = "max",
        process = function(events)
            if #events == 0 then return nil end
            local max_val = -math.huge
            for _, event in ipairs(events) do
                local value = field and event.data[field] or event.data
                max_val = math.max(max_val, tonumber(value) or -math.huge)
            end
            return max_val
        end
    }
end

--------------------------------------------------------------------------------
-- STREAM: Core streaming abstraction
--------------------------------------------------------------------------------
local Stream = {}
Stream.__index = Stream

function Stream.new()
    local self = setmetatable({}, Stream)
    self.operators = {}
    self.buffer = StreamBuffer.new(1000)
    self.watermark = 0
    self.window = nil
    self.aggregator = nil
    self.consumers = {}
    self.stats = {
        events_in = 0,
        events_out = 0,
        events_dropped = 0,
        windows_processed = 0
    }
    return self
end

function Stream:emit(data, timestamp, key)
    local event = Event.new(data, timestamp, key)
    return self:process(event)
end

function Stream:process(event)
    self.stats.events_in = self.stats.events_in + 1
    
    -- Apply operators in sequence
    local events = {event}
    
    for _, operator in ipairs(self.operators) do
        local new_events = {}
        for _, evt in ipairs(events) do
            local results = operator.process(evt)
            for _, result in ipairs(results) do
                table.insert(new_events, result)
            end
        end
        events = new_events
    end
    
    -- Add to window or buffer
    for _, evt in ipairs(events) do
        if self.window then
            self.window:add(evt)
        else
            if not self.buffer:push(evt) then
                self.stats.events_dropped = self.stats.events_dropped + 1
            end
        end
    end
    
    return true
end

function Stream:map(func)
    table.insert(self.operators, Operator.map(func))
    return self
end

function Stream:filter(predicate)
    table.insert(self.operators, Operator.filter(predicate))
    return self
end

function Stream:flatMap(func)
    table.insert(self.operators, Operator.flatMap(func))
    return self
end

function Stream:windowTumbling(size_ms)
    self.window = Window.tumbling(size_ms)
    return self
end

function Stream:windowSliding(size_ms, slide_ms)
    self.window = Window.sliding(size_ms, slide_ms)
    return self
end

function Stream:windowSession(gap_ms)
    self.window = Window.session(gap_ms)
    return self
end

function Stream:aggregate(aggregator)
    self.aggregator = aggregator
    return self
end

function Stream:forEach(consumer)
    table.insert(self.consumers, consumer)
    return self
end

function Stream:tick()
    local current_time = socket.gettime()
    
    -- Update watermark (simplified - in production, would be more sophisticated)
    self.watermark = current_time
    
    if self.window then
        -- Process completed windows
        local completed = self.window:getCompletedWindows(current_time, self.watermark)
        
        for _, window in ipairs(completed) do
            self.stats.windows_processed = self.stats.windows_processed + 1
            
            local result
            if self.aggregator then
                result = self.aggregator.process(window.events)
            else
                result = window.events
            end
            
            -- Send to consumers
            for _, consumer in ipairs(self.consumers) do
                consumer(result, window)
            end
            
            self.stats.events_out = self.stats.events_out + 1
        end
    else
        -- Process buffered events
        while not self.buffer:isEmpty() do
            local event = self.buffer:pop()
            
            for _, consumer in ipairs(self.consumers) do
                consumer(event.data, nil)
            end
            
            self.stats.events_out = self.stats.events_out + 1
        end
    end
    
    -- Check for backpressure
    if self.buffer:isFull() then
        print(string.format("[Warning] Stream buffer full, backpressure active"))
    end
end

function Stream:getStats()
    return {
        events_in = self.stats.events_in,
        events_out = self.stats.events_out,
        events_dropped = self.stats.events_dropped,
        buffer_size = self.buffer:size(),
        buffer_dropped = self.buffer.dropped,
        windows_processed = self.stats.windows_processed
    }
end

--------------------------------------------------------------------------------
-- STREAM BUILDER: Fluent API for creating pipelines
--------------------------------------------------------------------------------
local StreamBuilder = {}

function StreamBuilder.create()
    return Stream.new()
end

--------------------------------------------------------------------------------
-- DEMO: Real-time analytics examples
--------------------------------------------------------------------------------
local function runDemo()
    print("=== Real-Time Stream Processing Demo ===\n")
    
    -- Seed random
    math.randomseed(os.time())
    
    -- Demo 1: Simple transformation pipeline
    print("--- Demo 1: Transformation Pipeline ---")
    print("Processing sensor data with map and filter\n")
    
    local stream1 = StreamBuilder.create()
        :map(function(data) 
            return {temperature = data.value, unit = "C"}
        end)
        :filter(function(data)
            return data.temperature > 20  -- Only high temperatures
        end)
        :forEach(function(data)
            print(string.format("High temp alert: %.1f°C", data.temperature))
        end)
    
    -- Emit some sensor readings
    for i = 1, 10 do
        stream1:emit({value = 15 + math.random() * 20})
        stream1:tick()
        socket.sleep(0.1)
    end
    
    -- Demo 2: Tumbling window aggregation
    print("\n--- Demo 2: Tumbling Window Aggregation ---")
    print("Computing average temperature per 1-second window\n")
    
    local stream2 = StreamBuilder.create()
        :windowTumbling(1000)  -- 1 second windows
        :aggregate(Aggregator.average("temp"))
        :forEach(function(avg, window)
            print(string.format("Window [%.2f - %.2f]: Avg temp = %.2f°C",
                window.start_time, window.end_time, avg))
        end)
    
    local start_time = socket.gettime()
    for i = 1, 30 do
        local temp = 20 + math.sin(i * 0.5) * 5  -- Simulated temperature
        stream2:emit({temp = temp}, socket.gettime())
        stream2:tick()
        socket.sleep(0.1)
    end
    
    -- Demo 3: Sliding window analytics
    print("\n--- Demo 3: Sliding Window (Moving Average) ---")
    print("5-second window, sliding every 1 second\n")
    
    local stream3 = StreamBuilder.create()
        :windowSliding(5000, 1000)
        :aggregate(Aggregator.average("value"))
        :forEach(function(avg, window)
            print(string.format("Moving avg [%.1f - %.1f]: %.2f",
                window.start_time - start_time, window.end_time - start_time, avg))
        end)
    
    for i = 1, 50 do
        local value = 50 + math.random() * 20
        stream3:emit({value = value}, socket.gettime())
        
        if i % 5 == 0 then
            stream3:tick()
        end
        socket.sleep(0.2)
    end
    
    -- Demo 4: Multiple aggregations
    print("\n--- Demo 4: Multiple Aggregations ---")
    print("Computing sum, count, min, max on event stream\n")
    
    local results = {sum = 0, count = 0, min = math.huge, max = -math.huge}
    
    local stream4 = StreamBuilder.create()
        :windowTumbling(2000)
        :forEach(function(_, window)
            local sum_agg = Aggregator.sum("amount")
            local count_agg = Aggregator.count()
            local min_agg = Aggregator.min("amount")
            local max_agg = Aggregator.max("amount")
            
            local sum = sum_agg.process(window.events)
            local count = count_agg.process(window.events)
            local min = min_agg.process(window.events)
            local max = max_agg.process(window.events)
            
            print(string.format("Window: count=%d, sum=%.2f, min=%.2f, max=%.2f, avg=%.2f",
                count, sum, min, max, count > 0 and sum / count or 0))
        end)
    
    for i = 1, 40 do
        local amount = math.random() * 100
        stream4:emit({amount = amount}, socket.gettime())
        
        if i % 10 == 0 then
            stream4:tick()
        end
        socket.sleep(0.1)
    end
    
    -- Demo 5: FlatMap (word count)
    print("\n--- Demo 5: FlatMap (Word Count) ---")
    print("Processing text stream and counting words\n")
    
    local word_counts = {}
    
    local stream5 = StreamBuilder.create()
        :flatMap(function(text)
            local words = {}
            for word in text:gmatch("%S+") do
                table.insert(words, word:lower())
            end
            return words
        end)
        :forEach(function(word)
            word_counts[word] = (word_counts[word] or 0) + 1
        end)
    
    local sentences = {
        "hello world",
        "hello lua programming",
        "stream processing is powerful",
        "lua is fast",
        "real time analytics"
    }
    
    for _, sentence in ipairs(sentences) do
        stream5:emit(sentence)
        stream5:tick()
    end
    
    print("\nWord counts:")
    local sorted_words = {}
    for word, count in pairs(word_counts) do
        table.insert(sorted_words, {word = word, count = count})
    end
    table.sort(sorted_words, function(a, b) return a.count > b.count end)
    
    for i = 1, math.min(10, #sorted_words) do
        print(string.format("  %s: %d", sorted_words[i].word, sorted_words[i].count))
    end
    
    -- Print statistics
    print("\n--- Stream Statistics ---")
    local stats = stream4:getStats()
    print(string.format("Events in: %d", stats.events_in))
    print(string.format("Events out: %d", stats.events_out))
    print(string.format("Events dropped: %d", stats.events_dropped))
    print(string.format("Windows processed: %d", stats.windows_processed))
    
    print("\n--- Demo Complete ---")
    print("\nKey features demonstrated:")
    print("- Stream transformations (map, filter, flatMap)")
    print("- Tumbling windows for fixed-interval aggregation")
    print("- Sliding windows for moving averages")
    print("- Multiple aggregation functions (sum, count, avg, min, max)")
    print("- Backpressure handling with buffering")
    print("- Watermarks for time-based processing")
    print("- Pipeline composition with fluent API")
end

--------------------------------------------------------------------------------
-- MAIN
--------------------------------------------------------------------------------
if arg and arg[0] and arg[0]:match("real_time_system%.lua$") then
    runDemo()
end

return {
    Event = Event,
    Stream = Stream,
    StreamBuilder = StreamBuilder,
    Window = Window,
    WindowType = WindowType,
    Operator = Operator,
    Aggregator = Aggregator,
    StreamBuffer = StreamBuffer
}
