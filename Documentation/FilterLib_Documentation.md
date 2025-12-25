# FilterLib Documentation

## Overview
FilterLib provides flexible filtering and predicate combination utilities for data processing in Roblox games. It offers a powerful system for filtering data based on multiple conditions and combining predicates for complex filtering logic.

## Core Components

### Filter Class
The main filtering system that allows for conditional data processing.

**Location**: [`TLib/FilterLib/filter.luau`](TLib/FilterLib/filter.luau)

**Key Features**:
- Conditional filtering with positive and negative predicates
- Method chaining for complex filter combinations
- Flexible callback system for filtered data
- Support for both inclusion and exclusion logic

**API Reference**:

#### Constructor
```lua
local FilterLib = require(TLib.FilterLib)
local filter = FilterLib.Filter()
```

#### Methods

**If(predicate)**
- Adds a positive predicate (inclusion condition)
- Parameters:
  - `predicate`: Function that returns boolean for inclusion
- Returns: Filter instance for chaining
- Usage: `filter:If(function(item) return item.value > 10 end)`

**IfNot(predicate)**
- Adds a negative predicate (exclusion condition)
- Parameters:
  - `predicate`: Function that returns boolean for exclusion
- Returns: Filter instance for chaining
- Usage: `filter:IfNot(function(item) return item.hidden == true end)`

**Do(callback)**
- Sets the callback function for filtered items
- Parameters:
  - `callback`: Function to execute on filtered items
- Returns: Filter instance for chaining
- Usage: `filter:Do(function(item) print("Filtered:", item.name) end)`

**ForEach(tbl)**
- Applies the filter to all items in a table
- Parameters:
  - `tbl`: Table to filter
- Returns: Filter instance for chaining
- Usage: `filter:ForEach(itemsTable)`

#### Usage as Function
```lua
-- Direct function call with arguments
filter(item, additionalData)
```

### ArgFilter Function
Utility function for filtering function calls based on predicates.

**Location**: [`TLib/FilterLib/argFilter.luau`](TLib/FilterLib/argFilter.luau)

**Key Features**:
- Filters function execution based on argument predicates
- Returns filtered function that only executes when predicate passes
- Useful for conditional function execution

**API Reference**:

#### Function
```lua
local ArgFilter = require(TLib.FilterLib.FilterArgs)

local filteredFunction = ArgFilter(predicate, originalFunction)
```

**Parameters**:
- `predicate`: Function that takes the same arguments as the original function and returns boolean
- `originalFunction`: The function to conditionally execute

**Usage**:
```lua
local function logMessage(message)
    print("LOG:", message)
end

local isImportant = function(message)
    return message:find("ERROR") ~= nil
end

local filteredLog = ArgFilter(isImportant, logMessage)

-- Only logs messages containing "ERROR"
filteredLog("This is a normal message") -- Nothing happens
filteredLog("ERROR: Something went wrong") -- Logs the message
```

### CombinePredicates Function
Utility for combining multiple predicates with logical operations.

**Location**: [`TLib/FilterLib/combinePredicates.luau`](TLib/FilterLib/combinePredicates.luau)

**Key Features**:
- Combines multiple predicates with AND logic
- All predicates must return true for the combined predicate to pass
- Useful for complex filtering conditions

**API Reference**:

#### Function
```lua
local CombinePredicates = require(TLib.FilterLib.CombinePredicates)

local combinedPredicate = CombinePredicates(predicate1, predicate2, ...)
```

**Parameters**:
- `...`: Multiple predicate functions

**Usage**:
```lua
local isAdult = function(age) return age >= 18 end
local isMember = function(user) return user.memberStatus == "active" end
local hasPermission = function(user) return user.permissions.canAccess end

local canAccessFeature = CombinePredicates(isAdult, isMember, hasPermission)

-- Check if user can access feature
if canAccessFeature(user.age, user) then
    grantAccess()
end
```

## Usage Examples

### Basic Filtering
```lua
local FilterLib = require(TLib.FilterLib)

-- Create filter for active players
local activePlayerFilter = FilterLib.Filter()
    :If(function(player) return player.Character ~= nil end)
    :If(function(player) return player.Character.Humanoid.Health > 0 end)
    :IfNot(function(player) return player.Team == game.Teams.Spectators end)
    :Do(function(player)
        print("Active player:", player.Name)
    end)

-- Apply to all players
for _, player in game.Players:GetPlayers() do
    activePlayerFilter(player)
end
```

### Complex Data Filtering
```lua
local FilterLib = require(TLib.FilterLib)

-- Filter game items based on multiple criteria
local itemFilter = FilterLib.Filter()
    :If(function(item) return item.rarity == "legendary" end)
    :If(function(item) return item.level <= playerLevel end)
    :IfNot(function(item) return item.claimed end)
    :Do(function(item)
        displayItem(item)
    end)

-- Filter inventory items
for _, item in playerInventory do
    itemFilter(item)
end
```

### Event Filtering
```lua
local FilterLib = require(TLib.FilterLib)

-- Filter remote events
local chatFilter = FilterLib.Filter()
    :If(function(message) return #message > 0 end)
    :IfNot(function(message) return message:find("spam") end)
    :Do(function(message)
        broadcastMessage(message)
    end)

-- Apply filter to incoming chat
game.ReplicatedStorage.Events.Chat.OnServerEvent:Connect(function(player, message)
    chatFilter(message, player)
end)
```

### Method Chaining for Complex Logic
```lua
local FilterLib = require(TLib.FilterLib)

-- Complex filtering with method chaining
local complexFilter = FilterLib.Filter()
    :If(function(data) return data.active == true end)
    :If(function(data) return data.priority >= 5 end)
    :IfNot(function(data) return data.expired end)
    :IfNot(function(data) return data.hidden end)
    :Do(function(data)
        processHighPriorityData(data)
    end)
    :ForEach(dataArray)
```

### Predicate Combination
```lua
local FilterLib = require(TLib.FilterLib)

-- Define individual predicates
local isInRange = function(position, target, range)
    return (position - target).magnitude <= range
end

local isVisible = function(player)
    return player.Character and player.Character:FindFirstChild("Head")
end

local isNotFriendly = function(player, myTeam)
    return player.Team ~= myTeam
end

-- Combine predicates
local shouldAttack = FilterLib.CombinePredicates(
    function(position) return isInRange(position, myPosition, attackRange) end,
    function(player) return isVisible(player) end,
    function(player) return isNotFriendly(player, myTeam) end
)

-- Use combined predicate
if shouldAttack(targetPlayer.Position, targetPlayer) then
    attackTarget(targetPlayer)
end
```

### Conditional Function Execution
```lua
local FilterLib = require(TLib.FilterLib)

-- Create conditional functions
local logError = function(message)
    print("ERROR:", message)
end

local logWarning = function(message)
    print("WARNING:", message)
end

-- Filter based on message type
local errorFilter = FilterLib.ArgFilter(
    function(message) return message:find("ERROR") ~= nil end,
    logError
)

local warningFilter = FilterLib.ArgFilter(
    function(message) return message:find("WARNING") ~= nil end,
    logWarning
)

-- Use filtered functions
errorFilter("This is an ERROR message") -- Logs: ERROR: This is an ERROR message
warningFilter("This is a WARNING message") -- Logs: WARNING: This is a WARNING message
errorFilter("This is normal") -- Nothing happens
```

## Implementation Details

### Predicate Evaluation
- Positive predicates (If) use AND logic - all must pass
- Negative predicates (IfNot) use OR logic - any can fail
- Evaluation order is preserved for predictable behavior

### Performance Optimization
- Early termination for failed predicates
- Minimal function call overhead
- Efficient boolean logic operations

### Memory Management
- No persistent state between filter applications
- Lightweight predicate storage
- Automatic cleanup of temporary data

### Error Handling
- Graceful handling of predicate errors
- Type-safe predicate validation
- Clear error messages for debugging

## Best Practices

1. **Predicate Design**: Keep predicates simple and focused
2. **Order of Operations**: Place most restrictive predicates first
3. **Performance**: Use early termination predicates for optimization
4. **Readability**: Use descriptive predicate names and comments
5. **Testing**: Test individual predicates before combining
6. **Memory**: Avoid creating filters in performance-critical loops

## Advanced Features

### Dynamic Predicate Management
```lua
local filter = FilterLib.Filter()

-- Add predicates dynamically
if someCondition then
    filter:If(predicate1)
end

if anotherCondition then
    filter:If(predicate2)
end

-- Apply filter
filter:Do(callback):ForEach(data)
```

### Nested Filtering
```lua
local outerFilter = FilterLib.Filter()
    :If(function(item) return item.type == "container" end)
    :Do(function(container)
        -- Apply inner filter to container contents
        local innerFilter = FilterLib.Filter()
            :If(function(item) return item.value > 100 end)
            :Do(function(item) processValuableItem(item) end)
        
        for _, item in container.items do
            innerFilter(item)
        end
    end)
```

## Dependencies

- Standard Roblox APIs: No external dependencies
- [`DataLib`](TLib/DataLib/init.luau): Can be used together for data filtering

## Performance Characteristics

- **Predicate Evaluation**: O(n) where n is number of predicates
- **Memory Usage**: Minimal overhead per filter instance
- **Execution Speed**: Fast boolean operations with early termination
- **Scalability**: Efficient for hundreds of predicates per filter

## Integration

FilterLib integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for data container filtering
- Combine with [`InputLib`](TLib/InputLib/init.luau) for input validation
- Pair with [`NetLib`](TLib/NetLib/init.luau) for network message filtering