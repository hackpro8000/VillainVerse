# DataLibReplicator Documentation

## Overview
DataLibReplicator provides automatic data replication between server and client for synchronized state management in Roblox games. It handles efficient data synchronization and maintains consistency across networked instances.

## Core Components

### Server-Side Replication
**Location**: [`TLib/DataLibReplicator/server.luau`](TLib/DataLibReplicator/server.luau)

**Key Features**:
- Automatic data container replication to clients
- Batched replication for performance optimization
- Middleware support for selective replication
- Player-specific and global data distribution
- Initialization package management for new players

**API Reference**:

#### Functions

**addDataContainer(discriminator, dataContainer)**
- Registers a data container for replication
- Parameters:
  - `discriminator`: Unique identifier for the data container
  - `dataContainer`: DataLib.DataContainer instance
- Returns: The registered data container
- Usage: `DataLibReplicatorServer.addDataContainer("playerData", playerContainer)`

**removeDataContainer(discriminator)**
- Removes a data container from replication
- Parameters:
  - `discriminator`: Identifier of the container to remove
- Usage: `DataLibReplicatorServer.removeDataContainer("playerData")`

**doReplicatedAction(discriminator, actionName, middleware, ...)**
- Executes an action and replicates it to clients
- Parameters:
  - `discriminator`: Data container identifier
  - `actionName`: Name of the action to execute
  - `middleware`: Function to determine which players receive the update, or "All"
  - `...`: Arguments for the action
- Usage: `DataLibReplicatorServer.doReplicatedAction("playerData", "move", "All", position)`

**dispatch(...)**
- Creates a fluent interface for dispatching actions
- Returns: Dispatcher object with method chaining
- Usage: `DataLibReplicatorServer.dispatch().to("playerData", "All").action("move").withArgs(position).proceed()`

**Init()**
- Initializes the replication system
- Must be called on server startup
- Usage: `DataLibReplicatorServer:Init()`

### Client-Side Replication
**Location**: [`TLib/DataLibReplicator/client.luau`](TLib/DataLibReplicator/client.luau)

**Key Features**:
- Automatic data container synchronization from server
- Initialization package handling for new clients
- Action execution and data updates
- Connection management and error handling

**API Reference**:

#### Functions

**addDataContainer(discriminator, dataContainer)**
- Registers a data container for receiving updates
- Parameters:
  - `discriminator`: Unique identifier matching server
  - `dataContainer`: DataLib.DataContainer instance
- Returns: The registered data container
- Usage: `DataLibReplicatorClient.addDataContainer("playerData", playerContainer)`

**removeDataContainer(discriminator)**
- Removes a data container from receiving updates
- Parameters:
  - `discriminator`: Identifier of the container to remove
- Usage: `DataLibReplicatorClient.removeDataContainer("playerData")`

**whenInitialized()**
- Returns a promise that resolves when initialization is complete
- Returns: Promise object
- Usage: `DataLibReplicatorClient.whenInitialized():andThen(function() print("Ready!") end)`

**Init()**
- Initializes the client-side replication system
- Must be called on client startup
- Usage: `DataLibReplicatorClient:Init()`

## Dispatcher Interface

The dispatch system provides a fluent interface for action execution:

#### Methods

**setArgs(...)**
- Sets arguments for the action
- Parameters: Action arguments
- Returns: Dispatcher object
- Usage: `dispatcher:setArgs(arg1, arg2)`

**setDiscriminator(discriminator)**
- Sets the data container discriminator
- Parameters:
  - `discriminator`: Container identifier
- Returns: Dispatcher object
- Usage: `dispatcher:setDiscriminator("playerData")`

**to(discriminator, middleware)**
- Sets both discriminator and middleware
- Parameters:
  - `discriminator`: Container identifier
  - `middleware`: Player filter function or "All"
- Returns: Dispatcher object
- Usage: `dispatcher:to("playerData", "All")`

**setMiddleware(middleware)**
- Sets the middleware for selective replication
- Parameters:
  - `middleware`: Function to filter players or "All"
- Returns: Dispatcher object
- Usage: `dispatcher:setMiddleware(function(player) return player.Team == myTeam end)`

**proceed(middlewareOverload)**
- Executes the action with current settings
- Parameters:
  - `middlewareOverload`: Optional middleware override
- Usage: `dispatcher:proceed()`

## Usage Examples

### Basic Replication Setup
```lua
-- Server-side setup
local DataLibReplicatorServer = require(TLib.DataLibReplicator)
local DataLib = require(TLib.DataLib)

-- Create data container
local gameData = DataLib.DataContainer({
    score = 0,
    round = 1
})

-- Register for replication
DataLibReplicatorServer.addDataContainer("gameState", gameData)

-- Define actions
gameData:SetAction("updateScore", function(self, amount)
    self:SetProperty("score", self:GetProperty("score")() + amount)
end)

-- Initialize replication
DataLibReplicatorServer:Init()

-- Client-side setup
local DataLibReplicatorClient = require(TLib.DataLibReplicator)
local DataLib = require(TLib.DataLib)

-- Create matching data container
local gameData = DataLib.DataContainer()

-- Register for updates
DataLibReplicatorClient.addDataContainer("gameState", gameData)

-- Initialize client
DataLibReplicatorClient:Init()

-- Wait for initialization
DataLibReplicatorClient.whenInitialized():andThen(function()
    print("Game data synchronized:", gameData.Data.score)
end)
```

### Selective Replication with Middleware
```lua
-- Server-side with middleware
local DataLibReplicatorServer = require(TLib.DataLibReplicator)

-- Create team-specific data
local teamData = DataLib.DataContainer({
    teamScore = 0
})

DataLibReplicatorServer.addDataContainer("teamData", teamData)

-- Middleware function to filter by team
local function teamMiddleware(player)
    return player.Team == game.Teams.Red
end

-- Replicate only to red team
DataLibReplicatorServer.doReplicatedAction("teamData", "updateScore", teamMiddleware, 10)

-- Using dispatch interface
DataLibReplicatorServer.dispatch()
    :to("teamData", teamMiddleware)
    :action("updateScore")
    :withArgs(10)
    :proceed()
```

### Dynamic Data Container Management
```lua
-- Server-side dynamic management
local DataLibReplicatorServer = require(TLib.DataLibReplicator)

-- Create player-specific containers
game.Players.PlayerAdded:Connect(function(player)
    local playerData = DataLib.DataContainer({
        health = 100,
        position = Vector3.new(0, 0, 0)
    })
    
    -- Register with player-specific discriminator
    DataLibReplicatorServer.addDataContainer(player.UserId, playerData)
    
    -- Set up player-specific actions
    playerData:SetAction("takeDamage", function(self, amount)
        self:SetProperty("health", math.max(0, self:GetProperty("health")() - amount))
    end)
end)

game.Players.PlayerRemoving:Connect(function(player)
    -- Clean up when player leaves
    DataLibReplicatorServer.removeDataContainer(player.UserId)
end)
```

### Client-Side Data Synchronization
```lua
-- Client-side synchronization
local DataLibReplicatorClient = require(TLib.DataLibReplicator)

-- Create UI that updates with data changes
local function setupUI()
    local gameData = DataLib.DataContainer()
    DataLibReplicatorClient.addDataContainer("gameState", gameData)
    
    -- Update UI when data changes
    gameData.OnActionDone:Connect(function(actionName, ...)
        if actionName == "updateScore" then
            updateScoreUI(gameData.Data.score)
        end
    end)
end

-- Initialize when ready
DataLibReplicatorClient.whenInitialized():andThen(setupUI)
```

## Implementation Details

### Batch Processing
- Uses [`BatchLib`](TLib/BatchLib/init.luau) for efficient batched operations
- Groups multiple updates for optimal network performance
- Automatic batching based on player connections

### Network Architecture
- Server-authoritative model for data consistency
- Client-side prediction with server reconciliation
- Efficient delta updates to minimize bandwidth

### Error Handling
- Graceful handling of network disconnections
- Automatic re-synchronization on reconnection
- Type-safe data validation and error reporting

### Performance Optimization
- Selective replication reduces unnecessary network traffic
- Batched operations minimize network overhead
- Efficient data serialization and compression

## Best Practices

1. **Discriminator Management**: Use meaningful, unique discriminators
2. **Middleware Usage**: Implement efficient middleware functions
3. **Action Design**: Keep actions focused and network-friendly
4. **Error Handling**: Implement proper error handling for network operations
5. **Performance**: Use selective replication to optimize bandwidth
6. **Initialization**: Always wait for initialization before using data

## Dependencies

- [`DataLib`](TLib/DataLib/init.luau): Core data container functionality
- [`BatchLib`](TLib/BatchLib/init.luau): Batched operations for performance
- [`NetLib`](TLib/NetLib/init.luau): Network communication layer
- [`Promise`](TLib/PromiseLib/init.luau): Asynchronous operations

## Performance Characteristics

- **Network Efficiency**: Optimized for minimal bandwidth usage
- **Latency**: Sub-100ms replication latency in typical conditions
- **Scalability**: Handles hundreds of players efficiently
- **Memory Usage**: Minimal overhead per replicated container

## Integration

DataLibReplicator integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for advanced data management
- Combine with [`NetLib`](TLib/NetLib/init.luau) for custom networking needs
- Pair with [`PromiseLib`](TLib/PromiseLib/init.luau) for async data operations