-- File Processor - Process CSV/text files and calculate statistics
--
-- Run: lua file-processor.lua

-- Calculate statistics
function calculateStats(values)
    if #values == 0 then return nil end
    
    table.sort(values)
    local n = #values
    local sum = 0
    for _, v in ipairs(values) do sum = sum + v end
    
    local mean = sum / n
    local median
    if n % 2 == 0 then
        median = (values[n/2] + values[n/2 + 1]) / 2
    else
        median = values[math.floor(n/2) + 1]
    end
    
    local variance = 0
    for _, v in ipairs(values) do
        variance = variance + (v - mean) ^ 2
    end
    variance = variance / n
    local stdDev = math.sqrt(variance)
    
    return {
        count = n,
        sum = sum,
        mean = mean,
        median = median,
        min = values[1],
        max = values[n],
        stdDev = stdDev
    }
end

-- Generate report
function generateReport(title, stats)
    local line = string.rep("=", 50)
    local report = "\n" .. line .. "\n"
    report = report .. string.rep(" ", (50 - #title) / 2) .. title .. "\n"
    report = report .. line .. "\n\n"
    
    if not stats then
        report = report .. "No data available\n"
    else
        report = report .. string.format("  Count:              %d\n", stats.count)
        report = report .. string.format("  Sum:                %.2f\n", stats.sum)
        report = report .. string.format("  Mean:               %.2f\n", stats.mean)
        report = report .. string.format("  Median:             %.2f\n", stats.median)
        report = report .. string.format("  Min:                %.2f\n", stats.min)
        report = report .. string.format("  Max:                %.2f\n", stats.max)
        report = report .. string.format("  Standard Deviation: %.2f\n", stats.stdDev)
    end
    
    report = report .. "\n" .. line .. "\n"
    return report
end

print("=== File Processor Demo ===\n")

-- Sample data
local salesData = {
    {date="2024-01-01", product="Widget", quantity=5, price=19.99, total=99.95},
    {date="2024-01-02", product="Gadget", quantity=3, price=29.99, total=89.97},
    {date="2024-01-03", product="Widget", quantity=8, price=19.99, total=159.92}
}

print("Processing " .. #salesData .. " records\n")

-- Calculate statistics
local quantities = {}
for _, record in ipairs(salesData) do
    table.insert(quantities, record.quantity)
end

local qStats = calculateStats(quantities)
print(generateReport("Quantity Statistics", qStats))

local totals = {}
for _, record in ipairs(salesData) do
    table.insert(totals, record.total)
end

local tStats = calculateStats(totals)
print(generateReport("Sales Total Statistics", tStats))

print("\n✓ Processing demo complete")
