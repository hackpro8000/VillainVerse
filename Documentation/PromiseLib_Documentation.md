# PromiseLib Documentation

## Overview
PromiseLib provides promise-based asynchronous programming utilities for Roblox games. It offers a clean, chainable API for handling asynchronous operations with proper error handling, cancellation support, and timeout management.

## Core Components

### Promise Class
The main promise implementation for handling asynchronous operations.

**Location**: [`TLib/PromiseLib/promise.luau`](TLib/PromiseLib/promise.luau)

**Key Features**:
- Promise-based async operation handling
- Chainable operations (Then, Catch, Finally)
- Timeout handling and cancellation support
- Type-safe promise operations
- Automatic resource cleanup
- Error propagation and handling

**API Reference**:

#### Constructor
```lua
local PromiseLib = require(TLib.PromiseLib)
local promise = PromiseLib.new(function(resolve, reject, onCancel, onCleanup)
    -- Async operation here
    resolve(result)
    -- or reject(error)
end)
```

#### Methods

**Then(resolve)**
- Chains a success callback to the promise
- Parameters:
  - `resolve`: Function to execute on success
- Returns: The same promise for chaining
- Usage: `promise:Then(function(result) print(result) end)`

**Catch(reject)**
- Chains an error callback to the promise
- Parameters:
  - `reject`: Function to execute on error
- Returns: The same promise for chaining
- Usage: `promise:Catch(function(error) print("Error:", error) end)`

**Finally(final)**
- Chains a callback that executes regardless of success or failure
- Parameters:
  - `final`: Function to execute in all cases
- Returns: The same promise for chaining
- Usage: `promise:Finally(function(status, ...) print("Done:", status) end)`

**Wait()**
- Blocks until the promise completes
- Returns: The promise for method chaining
- Usage: `promise:Wait()`

**Unpack()**
- Unpacks the promise results
- Returns: Unpacked results from the promise
- Usage: `local result1, result2 = promise:Unpack()`

**Timeout(seconds, timeoutResult)**
- Sets a timeout for the promise
- Parameters:
  - `seconds`: Timeout duration in seconds
  - `timeoutResult`: Optional result to return on timeout
- Returns: The same promise for chaining
- Usage: `promise:Timeout(5, "Timeout occurred")`

**Cancel()**
- Cancels the promise if it's still pending
- Usage: `promise:Cancel()`

**Destroy()**
- Destroys the promise and cleans up resources
- Usage: `promise:Destroy()`

**GetStatus()**
- Gets the current status of the promise
- Returns: Promise status ("Pending", "Resolved", "Rejected", "Cancelled")
- Usage: `local status = promise:GetStatus()`

## Type Definitions

**Location**: [`TLib/PromiseLib/PromiseLibTypes.luau`](TLib/PromiseLib/PromiseLibTypes.luau)

### PromiseStatus
```lua
export type PromiseStatus = "Pending" | "Resolved" | "Rejected" | "Cancelled"
```

### PromiseBody
```lua
export type PromiseBody = (
    resolve     : (...any) -> (),
    reject      : (...any) -> (),
    onCancel    : (() -> ()) -> boolean,
    onCleanup   : (...any) -> ()
) -> ()
```

### Promise
```lua
export type Promise<ResolveHandler = () -> ()> = setmetatable<{}, PromiseMT<ResolveHandler>>
```

## Usage Examples

### Basic Promise Usage
```lua
local PromiseLib = require(TLib.PromiseLib)

-- Create a promise
local promise = PromiseLib.new(function(resolve, reject)
    task.delay(2, function()
        resolve("Success!")
    end)
end)

-- Handle the result
promise:Then(function(result)
    print("Result:", result) -- "Success!"
end):Catch(function(error)
    print("Error:", error)
end)
```

### Promise Chaining
```lua
local PromiseLib = require(TLib.PromiseLib)

-- Chain multiple async operations
PromiseLib.new(function(resolve, reject)
    task.delay(1, function()
        resolve("Step 1 complete")
    end)
end)
:Then(function(result)
    print(result)
    return "Step 2 complete"
end)
:Then(function(result)
    print(result)
    return "Step 3 complete"
end)
:Then(function(result)
    print("Final result:", result)
end)
:Catch(function(error)
    print("Chain failed:", error)
end)
```

### Error Handling
```lua
local PromiseLib = require(TLib.PromiseLib)

local function riskyOperation()
    return PromiseLib.new(function(resolve, reject)
        if math.random() > 0.5 then
            resolve("Operation successful")
        else
            reject("Operation failed")
        end
    end)
end

riskyOperation()
:Then(function(result)
    print("Success:", result)
end)
:Catch(function(error)
    print("Failed:", error)
    -- Retry logic
    return riskyOperation()
end)
:Then(function(result)
    print("Retry result:", result)
end)
```

### Timeout Handling
```lua
local PromiseLib = require(TLib.PromiseLib)

-- Create a promise with timeout
local slowOperation = PromiseLib.new(function(resolve, reject)
    task.delay(10, function()
        resolve("This took too long")
    end)
end)

-- Add timeout
slowOperation
:Timeout(3, "Operation timed out")
:Then(function(result)
    print("Result:", result)
end)
:Catch(function(error)
    print("Error:", error)
end)
```

### Cancellation Support
```lua
local PromiseLib = require(TLib.PromiseLib)

local longRunningPromise = PromiseLib.new(function(resolve, reject, onCancel, onCleanup)
    local connection = game:GetService("RunService").Heartbeat:Connect(function()
        -- Check if cancelled
        if onCancel() then
            connection:Disconnect()
            return
        end
        
        -- Do work
        print("Working...")
    end)
    
    onCleanup(function()
        connection:Disconnect()
    end)
    
    task.delay(5, function()
        resolve("Completed")
    end)
end)

-- Cancel after 2 seconds
task.delay(2, function()
    longRunningPromise:Cancel()
end)

longRunningPromise:Then(function(result)
    print("Result:", result)
end):Catch(function(error)
    print("Cancelled or failed:", error)
end)
```

### Resource Management
```lua
local PromiseLib = require(TLib.PromiseLib)
local CleanerLib = require(TLib.CleanerLib)

local function createResourcePromise()
    return PromiseLib.new(function(resolve, reject, onCancel, onCleanup)
        local cleaner = CleanerLib.Cleaner()
        
        -- Create resources
        local part = Instance.new("Part")
        part.Parent = workspace
        cleaner:Add(part)
        
        local connection = game:GetService("RunService").Heartbeat:Connect(function()
            -- Use resources
        end)
        cleaner:Add(connection)
        
        onCleanup(function()
            cleaner:Clean()
            cleaner:Destroy()
        end)
        
        resolve({part = part, connection = connection})
    end)
end

createResourcePromise()
:Then(function(resources)
    print("Resources created:", resources.part, resources.connection)
end)
:Finally(function(status, ...)
    print("Promise completed with status:", status)
end)
```

### Async Data Loading
```lua
local PromiseLib = require(TLib.PromiseLib)

local function loadPlayerData(playerId)
    return PromiseLib.new(function(resolve, reject)
        -- Simulate network request
        task.delay(math.random(1, 3), function()
            if math.random() > 0.1 then -- 90% success rate
                resolve({
                    id = playerId,
                    name = "Player" .. playerId,
                    level = math.random(1, 100),
                    items = {"Sword", "Shield", "Potion"}
                })
            else
                reject("Failed to load player data")
            end
        end)
    end)
end

-- Load multiple players concurrently
local playerPromises = {}
for i = 1, 5 do
    table.insert(playerPromises, loadPlayerData(i))
end

-- Wait for all to complete
PromiseLib.new(function(resolve, reject)
    local results = {}
    local completed = 0
    local failed = 0
    
    for _, promise in playerPromises do
        promise
        :Then(function(result)
            table.insert(results, result)
            completed += 1
            if completed + failed == #playerPromises then
                resolve(results)
            end
        end)
        :Catch(function(error)
            failed += 1
            if completed + failed == #playerPromises then
                resolve(results) -- Resolve with partial results
            end
        end)
    end
end)
:Then(function(allResults)
    print("Loaded", #allResults, "players")
    for _, player in allResults do
        print("Player:", player.name, "Level:", player.level)
    end
end)
```

### Promise Utilities
```lua
-- Wait for multiple promises
local function waitForAll(promises)
    return PromiseLib.new(function(resolve, reject)
        local results = {}
        local completed = 0
        local total = #promises
        
        for i, promise in promises do
            promise
            :Then(function(result)
                results[i] = result
                completed += 1
                if completed == total then
                    resolve(results)
                end
            end)
            :Catch(function(error)
                reject(error)
            end)
        end
    end)
end

-- Wait for first promise to complete
local function waitForAny(promises)
    return PromiseLib.new(function(resolve, reject)
        local completed = false
        
        for _, promise in promises do
            promise
            :Then(function(result)
                if not completed then
                    completed = true
                    resolve(result)
                end
            end)
            :Catch(function(error)
                if not completed then
                    completed = true
                    reject(error)
                end
            end)
        end
    end)
end
```

## Implementation Details

### State Management
- Promise maintains internal state (Pending, Resolved, Rejected, Cancelled)
- State transitions are atomic and thread-safe
- Once resolved/rejected/cancelled, state cannot change

### Error Propagation
- Errors propagate through the promise chain
- Catch handlers can recover from errors
- Unhandled rejections are logged as warnings

### Memory Management
- Automatic cleanup of resolved promises
- Proper disposal of event connections
- Resource cleanup via onCleanup callback

### Performance Optimization
- Minimal overhead for promise operations
- Efficient chaining without intermediate promise creation
- Optimized error handling and propagation

## Best Practices

### Promise Creation
```lua
-- Always handle both success and failure
promise:Then(handleSuccess):Catch(handleFailure)

-- Use Finally for cleanup
promise:Then(handleSuccess):Catch(handleFailure):Finally(cleanup)

-- Set reasonable timeouts
promise:Timeout(10, "Request timed out")
```

### Error Handling
```lua
-- Never ignore errors
promise:Catch(function(error)
    warn("Promise failed:", error)
    -- Handle or re-throw
end)

-- Use specific error types
promise:Catch(function(error)
    if error == "Timeout" then
        handleTimeout()
    elseif error == "NetworkError" then
        handleNetworkError()
    else
        handleGenericError(error)
    end
end)
```

### Resource Management
```lua
-- Always clean up resources
PromiseLib.new(function(resolve, reject, onCancel, onCleanup)
    local resources = setupResources()
    
    onCleanup(function()
        cleanupResources(resources)
    end)
    
    -- Use resources...
end)
```

## Dependencies

- [`CleanerLib`](TLib/CleanerLib/init.luau): Used for resource cleanup
- [`OrderedSignal`](TLib/OrderedSignal/init.luau): Used for event handling

## Performance Characteristics

- **Promise Creation**: O(1) for creating promises
- **Chaining**: O(1) for adding handlers
- **Execution**: O(n) where n is number of handlers
- **Memory Usage**: Minimal overhead per promise

## Integration

PromiseLib integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for async data operations
- Combine with [`NetLib`](TLib/NetLib/init.luau) for async networking
- Pair with [`CleanerLib`](TLib/CleanerLib/init.luau) for resource management