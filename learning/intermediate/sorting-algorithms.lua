-- Sorting Algorithms - QuickSort, MergeSort, BubbleSort
--
-- Run: lua sorting-algorithms.lua

-- QuickSort
function quickSort(arr)
    if #arr <= 1 then return arr end
    
    local pivot = arr[1]
    local left, right = {}, {}
    
    for i = 2, #arr do
        if arr[i] < pivot then
            table.insert(left, arr[i])
        else
            table.insert(right, arr[i])
        end
    end
    
    return concat(quickSort(left), {pivot}, quickSort(right))
end

-- Helper function to concatenate tables
function concat(...)
    local result = {}
    for _, t in ipairs({...}) do
        for _, v in ipairs(t) do
            table.insert(result, v)
        end
    end
    return result
end

-- MergeSort
function mergeSort(arr)
    if #arr <= 1 then return arr end
    
    local mid = math.floor(#arr / 2)
    local left = {table.unpack(arr, 1, mid)}
    local right = {table.unpack(arr, mid + 1)}
    
    return merge(mergeSort(left), mergeSort(right))
end

function merge(left, right)
    local result = {}
    local i, j = 1, 1
    
    while i <= #left and j <= #right do
        if left[i] <= right[j] then
            table.insert(result, left[i])
            i = i + 1
        else
            table.insert(result, right[j])
            j = j + 1
        end
    end
    
    while i <= #left do
        table.insert(result, left[i])
        i = i + 1
    end
    
    while j <= #right do
        table.insert(result, right[j])
        j = j + 1
    end
    
    return result
end

-- BubbleSort
function bubbleSort(arr)
    local n = #arr
    local result = {table.unpack(arr)}
    
    for i = 1, n - 1 do
        local swapped = false
        for j = 1, n - i do
            if result[j] > result[j + 1] then
                result[j], result[j + 1] = result[j + 1], result[j]
                swapped = true
            end
        end
        if not swapped then break end
    end
    
    return result
end

-- Check if sorted
function isSorted(arr)
    for i = 1, #arr - 1 do
        if arr[i] > arr[i + 1] then return false end
    end
    return true
end

print("=== Sorting Algorithms Demo ===\n")

-- Small array test
print("1. Small Array Test:")
local small = {64, 34, 25, 12, 22, 11, 90}
print("   Original: " .. table.concat(small, ", "))
print("   QuickSort: " .. table.concat(quickSort(small), ", "))
print("   MergeSort: " .. table.concat(mergeSort(small), ", "))
print("   BubbleSort: " .. table.concat(bubbleSort(small), ", "))

print("\n✓ Sorting demo complete")
