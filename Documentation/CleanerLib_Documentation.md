# CleanerLib Documentation

## Overview
CleanerLib provides comprehensive cleanup utilities for managing resources and preventing memory leaks in Roblox games. It offers a centralized system for automatic resource cleanup and lifecycle management.

## Core Components

### Cleaner Class
The main class that manages cleanup operations for various resource types.

**Location**: [`TLib/CleanerLib/cleaner.luau`](TLib/CleanerLib/cleaner.luau)

**Key Features**:
- Automatic cleanup of multiple resource types
- Support for Instances, RBXScriptConnections, threads, functions, and tables
- Type-safe cleanup operations
- Recursive cleanup for nested tables
- Memory leak prevention
- Centralized resource management

**API Reference**:

#### Constructor
```lua
local CleanerLib = require(TLib.CleanerLib)
local cleaner = CleanerLib.Cleaner()
```

#### Methods

**New(class, ...)**
- Creates a new instance and automatically registers it for cleanup
- Parameters:
  - `class`: A class with a `new` method
  - `...`: Arguments to pass to the class constructor
- Returns: The created instance
- Usage: `local instance = cleaner:New(SomeClass, arg1, arg2)`

**Add(cleanable)**
- Registers a resource for cleanup
- Parameters:
  - `cleanable`: Any resource that can be cleaned (Instance, Connection, thread, function, or table)
- Usage: `cleaner:Add(resource)`

**Remove(cleanable)**
- Removes a resource from the cleanup list
- Parameters:
  - `cleanable`: The resource to remove from cleanup
- Usage: `cleaner:Remove(resource)`

**Clean()**
- Executes all cleanup operations and clears the cleanup list
- Usage: `cleaner:Clean()`

**Destroy()**
- Performs cleanup and destroys the cleaner instance
- Usage: `cleaner:Destroy()`

## Helper Functions

**Location**: [`TLib/CleanerLib/helper.luau`](TLib/CleanerLib/helper.luau)

### DisposeOfTable(table, recursive)
- Recursively disposes of table contents
- Parameters:
  - `table`: The table to dispose of
  - `recursive`: Whether to recursively dispose of nested tables
- Usage: `Helper.DisposeOfTable(myTable, true)`

## Type Definitions

**Location**: [`TLib/CleanerLib/types.luau`](TLib/CleanerLib/types.luau)

### Constructible
```lua
export type Constructible = {
    new : () -> any
}
```
Represents a class that can be constructed with a `new` method.

### Cleanable
```lua
export type Cleanable = Instance | RBXScriptConnection | thread | (() -> ()) | CleanableTable
```
Represents any resource that can be cleaned up.

### CleanableTable
```lua
export type CleanableTable = {
    ["Destroy" | "Clean" | "Disconnect"] : (self : CleanableTable) -> ()
}
```
Represents a table with cleanup methods.

### Cleaner
```lua
export type Cleaner = setmetatable<CleanerData, CleanerMT>
```

## Usage Examples

### Basic Resource Management
```lua
local CleanerLib = require(TLib.CleanerLib)
local cleaner = CleanerLib.Cleaner()

-- Clean up an Instance
local part = Instance.new("Part")
part.Parent = workspace
cleaner:Add(part)

-- Clean up a Connection
local connection = game:GetService("RunService").Heartbeat:Connect(function() end)
cleaner:Add(connection)

-- Clean up a thread
local thread = task.spawn(function() end)
cleaner:Add(thread)

-- Clean up a function
local cleanupFunction = function()
    print("Cleaning up...")
end
cleaner:Add(cleanupFunction)

-- Execute all cleanup
cleaner:Clean()
```

### Automatic Instance Creation
```lua
local cleaner = CleanerLib.Cleaner()

-- Create and automatically register for cleanup
local part = cleaner:New(Instance.new, "Part")
part.Parent = workspace

local connection = cleaner:New(game:GetService("RunService").Heartbeat:Connect, function() end)

-- Clean up everything at once
cleaner:Clean()
```

### Table Cleanup
```lua
local cleaner = CleanerLib.Cleaner()

-- Table with Destroy method
local customObject = {
    Destroy = function(self)
        print("Destroying custom object")
    end
}
cleaner:Add(customObject)

-- Table with Clean method
local dataContainer = {
    Clean = function(self)
        print("Cleaning data container")
    end
}
cleaner:Add(dataContainer)

-- Table with Disconnect method
local eventHandler = {
    Disconnect = function(self)
        print("Disconnecting event handler")
    end
}
cleaner:Add(eventHandler)

cleaner:Clean()
```

### Game Lifecycle Management
```lua
local CleanerLib = require(TLib.CleanerLib)

-- Create a cleaner for the entire game session
local gameCleaner = CleanerLib.Cleaner()

-- Function to setup game resources
local function setupGame()
    -- Create game objects
    local playerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
    local screenGui = Instance.new("ScreenGui")
    screenGui.Parent = playerGui
    gameCleaner:Add(screenGui)
    
    -- Setup connections
    local connection = game:GetService("Players").PlayerAdded:Connect(function(player)
        print("Player joined:", player.Name)
    end)
    gameCleaner:Add(connection)
    
    -- Setup threads
    local gameLoop = task.spawn(function()
        while true do
            task.wait(1)
            print("Game loop tick")
        end
    end)
    gameCleaner:Add(gameLoop)
end

-- Function to cleanup game
local function cleanupGame()
    gameCleaner:Clean()
    gameCleaner:Destroy()
end

-- Setup and cleanup
setupGame()
-- ... game runs ...
cleanupGame()
```

### Component System Integration
```lua
local CleanerLib = require(TLib.CleanerLib)

-- Component base class
local Component = {}
Component.__index = Component

function Component.new()
    local self = setmetatable({}, Component)
    self._cleaner = CleanerLib.Cleaner()
    return self
end

function Component:AddResource(resource)
    self._cleaner:Add(resource)
end

function Component:Destroy()
    self._cleaner:Clean()
    self._cleaner:Destroy()
end

-- Usage
local myComponent = Component.new()

-- Add resources to component
myComponent:AddResource(Instance.new("Part"))
myComponent:AddResource(game:GetService("RunService").Heartbeat:Connect(function() end))

-- Cleanup when component is no longer needed
myComponent:Destroy()
```

## Implementation Details

### Resource Type Detection
The cleaner automatically detects the type of resource and applies the appropriate cleanup method:
- **Instances**: Calls `Destroy()` if the instance exists and has a parent
- **RBXScriptConnections**: Calls `Disconnect()` if the connection is active
- **Threads**: Calls `task.cancel()` to stop the thread
- **Functions**: Calls the function directly
- **Tables**: Checks for and calls `Destroy()`, `Clean()`, or `Disconnect()` methods

### Cleanup Order
Resources are cleaned up in the order they were added (FIFO - First In, First Out).

### Memory Management
- Automatic cleanup prevents memory leaks
- Recursive table disposal prevents nested memory leaks
- Proper resource disposal ensures system resources are freed

### Error Handling
- Safe cleanup operations prevent errors during cleanup
- Type checking ensures appropriate cleanup methods are called
- Graceful handling of already-disposed resources

## Best Practices

1. **Early Registration**: Register resources for cleanup as soon as they're created
2. **Scope Management**: Use cleaners for specific scopes (components, systems, etc.)
3. **Cleanup Timing**: Clean up resources when they're no longer needed
4. **Error Safety**: Ensure cleanup operations don't throw errors
5. **Resource Tracking**: Use cleaners to track all resources in a system

## Advanced Features

### Nested Cleaners
```lua
local parentCleaner = CleanerLib.Cleaner()
local childCleaner = CleanerLib.Cleaner()

-- Add child cleaner to parent
parentCleaner:Add(childCleaner)

-- When parent is cleaned, child is also cleaned
parentCleaner:Clean() -- This also cleans childCleaner
```

### Conditional Cleanup
```lua
local cleaner = CleanerLib.Cleaner()

-- Add resources conditionally
if someCondition then
    cleaner:Add(resource1)
end

if anotherCondition then
    cleaner:Add(resource2)
end

-- Only clean what was added
cleaner:Clean()
```

## Dependencies

- Standard Roblox APIs: `task.cancel()`, `Instance:Destroy()`, `RBXScriptConnection:Disconnect()`

## Performance Characteristics

- **Memory Usage**: Minimal overhead per registered resource
- **Cleanup Speed**: O(n) where n is the number of registered resources
- **Type Detection**: Fast type checking using `typeof()`
- **Error Safety**: No performance impact from error handling

## Integration

CleanerLib integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for data container cleanup
- Combine with [`OrderedSignal`](TLib/OrderedSignal/init.luau) for event cleanup
- Pair with [`PromiseLib`](TLib/PromiseLib/init.luau) for async operation cleanup