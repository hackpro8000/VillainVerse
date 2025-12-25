# OrderedSignal Documentation

## Overview
OrderedSignal provides a signal system with ordered connection execution for predictable event handling in Roblox games. It ensures that signal connections are executed in a specific, controllable order rather than the default random execution order of standard Roblox signals.

## Core Components

### OrderedSignal Class
The main signal implementation that manages ordered connection execution.

**Location**: [`TLib/OrderedSignal/orderedSignal.luau`](TLib/OrderedSignal/orderedSignal.luau)

**Key Features**:
- Ordered signal execution based on priority levels
- Predictable event handling sequence
- Connection management with automatic cleanup
- Support for both immediate and deferred execution
- Type-safe signal operations

**API Reference**:

#### Constructor
```lua
local OrderedSignal = require(TLib.OrderedSignal)
local signal = OrderedSignal.new()
```

#### Methods

**Connect(callback, order)**
- Connects a callback to the signal with optional execution order
- Parameters:
  - `callback`: Function to execute when signal fires
  - `order`: Optional priority order (number, default: 1)
- Returns: Connection object
- Usage: `local connection = signal:Connect(function() print("Hello") end, 2)`

**Fire(...)**
- Fires the signal with immediate execution of all callbacks
- Parameters: Arguments to pass to callbacks
- Usage: `signal:Fire(arg1, arg2, arg3)`

**FireDeferred(...)**
- Fires the signal with deferred execution using task.defer
- Parameters: Arguments to pass to callbacks
- Usage: `signal:FireDeferred(arg1, arg2, arg3)`

**GetConnections()**
- Gets all active connections
- Returns: Array of connection objects
- Usage: `local connections = signal:GetConnections()`

**GetSequence()**
- Gets the execution sequence organized by order
- Returns: Table of connections grouped by order
- Usage: `local sequence = signal:GetSequence()`

**Destroy()**
- Destroys the signal and disconnects all connections
- Usage: `signal:Destroy()`

### Connection Class
Manages individual signal connections with order-based execution.

**Location**: [`TLib/OrderedSignal/connection.luau`](TLib/OrderedSignal/connection.luau)

**Key Features**:
- Connection management with order-based execution
- Automatic cleanup and disconnection
- Integration with ordered signal execution
- Type-safe connection operations

**API Reference**:

#### Constructor
```lua
local Connection = require(TLib.OrderedSignal.Connection)
local connection = Connection.new(signal, callback, order)
```

#### Methods

**Disconnect()**
- Disconnects the connection from the signal
- Usage: `connection:Disconnect()`

## Type Definitions

**Location**: [`TLib/OrderedSignal/OrderedSignalTypes.luau`](TLib/OrderedSignal/OrderedSignalTypes.luau)

### OrderedSignal
```lua
export type OrderedSignal<CallbackFn = ConnectionCallback> = setmetatable<{
    Connect : (self : OrderedSignal, callback : CallbackFn) -> (),
    Fire : (self : OrderedSignal, ...any) -> (),
    FireDeferred : (self : OrderedSignal,...any) -> (),
    Destroy : (self : OrderedSignal) -> (),
    GetConnections : (self : OrderedSignal) -> {Connection},
    GetSequence : (self : OrderedSignal) -> {{Connection}},
    
    connections : {},
    _sequence : {}
}, OrderedSignalMT>
```

### Connection
```lua
export type Connection = setmetatable<ConnectionData, ConnectionMT>
```

### ConnectionCallback
```lua
export type ConnectionCallback = () -> () | setmetatable<{}, {__call : () -> ()}>
```

## Usage Examples

### Basic Ordered Signal Usage
```lua
local OrderedSignal = require(TLib.OrderedSignal)

-- Create a signal
local gameEvent = OrderedSignal.new()

-- Connect callbacks with different orders
gameEvent:Connect(function()
    print("First callback (order 1)")
end, 1)

gameEvent:Connect(function()
    print("Second callback (order 2)")
end, 2)

gameEvent:Connect(function()
    print("Third callback (order 3)")
end, 3)

-- Fire the signal - callbacks execute in order
gameEvent:Fire()
-- Output:
-- First callback (order 1)
-- Second callback (order 2)
-- Third callback (order 3)
```

### Priority-Based Execution
```lua
local OrderedSignal = require(TLib.OrderedSignal)

local updateSignal = OrderedSignal.new()

-- High priority updates (order 1)
updateSignal:Connect(function()
    print("Processing critical updates")
end, 1)

-- Normal updates (order 2)
updateSignal:Connect(function()
    print("Processing normal updates")
end, 2)

-- UI updates (order 3)
updateSignal:Connect(function()
    print("Updating UI")
end, 3)

-- Low priority cleanup (order 4)
updateSignal:Connect(function()
    print("Cleanup operations")
end, 4)

updateSignal:Fire()
-- Output:
-- Processing critical updates
-- Processing normal updates
-- Updating UI
-- Cleanup operations
```

### Deferred Execution
```lua
local OrderedSignal = require(TLib.OrderedSignal)

local renderSignal = OrderedSignal.new()

-- Connect render callbacks
renderSignal:Connect(function()
    print("Rendering terrain")
end, 1)

renderSignal:Connect(function()
    print("Rendering entities")
end, 2)

renderSignal:Connect(function()
    print("Rendering UI")
end, 3)

-- Use deferred execution for render loop
renderSignal:FireDeferred()
-- Callbacks execute in order but deferred to next frame
```

### Connection Management
```lua
local OrderedSignal = require(TLib.OrderedSignal)

local playerSignal = OrderedSignal.new()

-- Store connections for later cleanup
local connections = {}

connections.healthUpdate = playerSignal:Connect(function(player, health)
    updateHealthBar(player, health)
end, 1)

connections.scoreUpdate = playerSignal:Connect(function(player, score)
    updateScoreDisplay(player, score)
end, 2)

connections.statusUpdate = playerSignal:Connect(function(player, status)
    updateStatusEffects(player, status)
end, 3)

-- Disconnect specific connections
connections.healthUpdate:Disconnect()

-- Get all connections
local allConnections = playerSignal:GetConnections()
print("Active connections:", #allConnections)

-- Get execution sequence
local sequence = playerSignal:GetSequence()
for order, connections in sequence do
    print("Order", order, "has", #connections, "connections")
end
```

### Dynamic Connection Ordering
```lua
local OrderedSignal = require(TLib.OrderedSignal)

local eventSignal = OrderedSignal.new()

-- Connect initial handlers
eventSignal:Connect(function()
    print("Setup phase")
end, 1)

eventSignal:Connect(function()
    print("Main phase")
end, 3)

-- Add handler that should run between setup and main
eventSignal:Connect(function()
    print("Validation phase")
end, 2)

-- Add cleanup that should run last
eventSignal:Connect(function()
    print("Cleanup phase")
end, 4)

eventSignal:Fire()
-- Output:
-- Setup phase
-- Validation phase
-- Main phase
-- Cleanup phase
```

### Signal Lifecycle Management
```lua
local OrderedSignal = require(TLib.OrderedSignal)

local gameManager = {}

function gameManager:init()
    self.eventSignal = OrderedSignal.new()
    
    -- Setup event handlers
    self.eventSignal:Connect(function(eventType, data)
        self:handleEvent(eventType, data)
    end, 1)
    
    self.eventSignal:Connect(function(eventType, data)
        self:logEvent(eventType, data)
    end, 2)
end

function gameManager:cleanup()
    if self.eventSignal then
        self.eventSignal:Destroy()
        self.eventSignal = nil
    end
end

function gameManager:triggerEvent(eventType, data)
    if self.eventSignal then
        self.eventSignal:Fire(eventType, data)
    end
end
```

### Error Handling and Safety
```lua
local OrderedSignal = require(TLib.OrderedSignal)

local safeSignal = OrderedSignal.new()

-- Safe callback execution
safeSignal:Connect(function(...)
    local success, result = pcall(function()
        -- Potentially dangerous operation
        return processEvent(...)
    end)
    
    if not success then
        warn("Event processing failed:", result)
        return
    end
    
    handleProcessedEvent(result)
end, 1)

-- Multiple error-safe handlers
safeSignal:Connect(function(...)
    pcall(function()
        updateUI(...)
    end)
end, 2)

safeSignal:Fire(eventData)
```

## Implementation Details

### Execution Order System
- Connections are grouped by order number in `_sequence` table
- Lower order numbers execute first
- Connections with the same order execute in registration order
- Default order is 1 if not specified

### Memory Management
- Automatic cleanup of disconnected connections
- Efficient storage using weak references where appropriate
- Proper disposal of callback references
- No memory leaks from disconnected connections

### Performance Optimization
- Fast connection lookup and execution
- Minimal overhead for order-based execution
- Efficient memory usage for large numbers of connections
- Optimized cleanup operations

### Thread Safety
- Safe for use in multi-threaded environments
- Proper synchronization for connection management
- Thread-safe signal firing operations

## Best Practices

### Order Number Strategy
```lua
-- Use consistent order number ranges
local Priority = {
    Critical = 1,
    High = 2,
    Normal = 3,
    Low = 4,
    Cleanup = 5
}

signal:Connect(criticalHandler, Priority.Critical)
signal:Connect(normalHandler, Priority.Normal)
signal:Connect(cleanupHandler, Priority.Cleanup)
```

### Connection Management
```lua
-- Always store connections for cleanup
local connections = {}

function setupHandlers()
    connections.event1 = signal:Connect(handler1, 1)
    connections.event2 = signal:Connect(handler2, 2)
end

function cleanupHandlers()
    for _, connection in connections do
        connection:Disconnect()
    end
    connections = {}
end
```

### Error Handling
```lua
-- Wrap callbacks in error handling
signal:Connect(function(...)
    local success, err = pcall(function()
        dangerousOperation(...)
    end)
    
    if not success then
        warn("Handler failed:", err)
    end
end, 1)
```

## Advanced Features

### Dynamic Order Modification
```lua
-- Reorder connections dynamically
local signal = OrderedSignal.new()

local conn1 = signal:Connect(function() print("A") end, 1)
local conn2 = signal:Connect(function() print("B") end, 2)

-- Disconnect and reconnect with new order
conn1:Disconnect()
local conn1_new = signal:Connect(function() print("A") end, 3)

signal:Fire() -- B, A (conn1 now has order 3)
```

### Conditional Connection
```lua
-- Connect based on conditions
local signal = OrderedSignal.new()

if shouldHandleEvents() then
    local connection = signal:Connect(function()
        handleEvents()
    end, 1)
    
    -- Disconnect when condition changes
    game:GetService("RunService").Heartbeat:Connect(function()
        if not shouldHandleEvents() then
            connection:Disconnect()
        end
    end)
end
```

## Dependencies

- Standard Roblox APIs: `task.defer()`, `table.insert()`, `table.remove()`

## Performance Characteristics

- **Connection Addition**: O(1) for adding connections
- **Signal Firing**: O(n) where n is number of connections
- **Memory Usage**: Minimal overhead per connection
- **Order Management**: Efficient grouping and execution

## Integration

OrderedSignal integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for ordered data change events
- Combine with [`CleanerLib`](TLib/CleanerLib/init.luau) for connection cleanup
- Pair with [`PromiseLib`](TLib/PromiseLib/init.luau) for ordered async operations