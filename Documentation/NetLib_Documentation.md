# NetLib Documentation

## Overview
NetLib provides networking utilities and abstractions for Roblox game development. It offers a clean interface for client-server communication, remote event management, and network optimization.

## Core Components

### NetLibClient
Client-side networking utilities for handling remote events and functions.

**Location**: [`TLib/NetLib/NetLibClient.luau`](TLib/NetLib/NetLibClient.luau)

**Key Features**:
- Client-side remote event and function management
- Automatic remote object discovery and validation
- Connection management and cleanup
- Type-safe networking operations
- Error handling and timeout management

**API Reference**:

#### Functions

**RemoteEvent(name, callback)**
- Creates or retrieves a remote event on the client
- Parameters:
  - `name`: String identifier for the remote event
  - `callback`: Optional callback function for event handling
- Returns: RemoteEvent instance and optional connection
- Usage: `local event, connection = NetLibClient.RemoteEvent("PlayerAction", onPlayerAction)`

**RemoteFunction(name)**
- Creates or retrieves a remote function on the client
- Parameters:
  - `name`: String identifier for the remote function
- Returns: RemoteFunction instance
- Usage: `local func = NetLibClient.RemoteFunction("GetData")`

### NetLibServer
Server-side networking utilities for managing remote events and functions.

**Location**: [`TLib/NetLib/NetLibServer.luau`](TLib/NetLib/NetLibServer.luau)

**Key Features**:
- Server-side remote event and function creation
- Automatic container management for remote objects
- Connection handling and validation
- Type-safe server networking operations

**API Reference**:

#### Functions

**RemoteEvent(name)**
- Creates or retrieves a remote event on the server
- Parameters:
  - `name`: String identifier for the remote event
- Returns: RemoteEvent instance and optional connection
- Usage: `local event, connection = NetLibServer.RemoteEvent("PlayerAction")`

**RemoteFunction(name)**
- Creates or retrieves a remote function on the server
- Parameters:
  - `name`: String identifier for the remote function
- Returns: RemoteFunction instance
- Usage: `local func = NetLibServer.RemoteFunction("GetData")`

### NetLibUtils
Utility functions for networking operations.

**Location**: [`TLib/NetLib/NetLibUtils.luau`](TLib/NetLib/NetLibUtils.luau)

**Key Features**:
- Remote object discovery and validation
- Asynchronous remote function calls
- Error handling and timeout management
- Type-safe utility operations

**API Reference**:

#### Functions

**WaitAssert(parent, childName, msg)**
- Waits for a child object to exist with timeout and error handling
- Parameters:
  - `parent`: Parent instance to search in
  - `childName`: Name of the child to find
  - `msg`: Optional error message for timeout
- Returns: The found child instance
- Usage: `local remote = NetLibUtils.WaitAssert(folder, "MyRemote", "Remote not found!")`

**Async(remoteFunction, ...)**
- Executes a remote function asynchronously using promises
- Parameters:
  - `remoteFunction`: The remote function to call
  - `...`: Arguments to pass to the remote function
- Returns: Promise object for the remote call
- Usage: `NetLibUtils.Async(remoteFunc, arg1, arg2):andThen(handleResult):catch(handleError)`

## Implementation Details

### Remote Object Management
- Automatic creation of remote event and function containers
- Server-side container creation with proper naming conventions
- Client-side container discovery and validation
- Automatic cleanup and resource management

### Error Handling
- Comprehensive error checking for remote object existence
- Timeout handling for remote object discovery
- Graceful handling of network disconnections
- Type-safe operations with proper validation

### Performance Optimization
- Efficient remote object lookup and caching
- Minimal overhead for remote operations
- Optimized connection management
- Efficient error handling without performance impact

## Usage Examples

### Basic Remote Event Setup
```lua
-- Server-side setup
local NetLibServer = require(TLib.NetLib.NetLibServer)

-- Create remote events
local playerActionEvent = NetLibServer.RemoteEvent("PlayerAction")
local chatEvent = NetLibServer.RemoteEvent("ChatMessage")

-- Set up event handlers
playerActionEvent.OnServerEvent:Connect(function(player, action, data)
    print(player.Name, "performed action:", action, "with data:", data)
    -- Handle the action
end)

chatEvent.OnServerEvent:Connect(function(player, message)
    -- Broadcast message to all players
    chatEvent:FireAllClients(player.Name, message)
end)

-- Client-side setup
local NetLibClient = require(TLib.NetLib.NetLibClient)

-- Get remote events
local playerActionEvent = NetLibClient.RemoteEvent("PlayerAction")
local chatEvent = NetLibClient.RemoteEvent("ChatMessage")

-- Set up event handlers
playerActionEvent.OnClientEvent:Connect(function(action, data)
    print("Received action:", action, "with data:", data)
    -- Handle the action on client
end)

chatEvent.OnClientEvent:Connect(function(playerName, message)
    displayChatMessage(playerName, message)
end)
```

### Remote Function Usage
```lua
-- Server-side remote function
local NetLibServer = require(TLib.NetLib.NetLibServer)

local getDataFunction = NetLibServer.RemoteFunction("GetData")

getDataFunction.OnServerInvoke = function(player, requestType)
    if requestType == "playerData" then
        return getPlayerData(player)
    elseif requestType == "gameState" then
        return getGameState()
    else
        return nil
    end
end

-- Client-side remote function call
local NetLibClient = require(TLib.NetLib.NetLibClient)

local getDataFunction = NetLibClient.RemoteFunction("GetData")

-- Synchronous call
local playerData = getDataFunction:InvokeServer("playerData")

-- Asynchronous call using utils
local NetLibUtils = require(TLib.NetLib.NetLibUtils)

NetLibUtils.Async(getDataFunction, "gameState")
    :andThen(function(gameState)
        updateUI(gameState)
    end)
    :catch(function(error)
        print("Failed to get game state:", error)
    end)
```

### Advanced Event Management
```lua
-- Server-side event management with validation
local NetLibServer = require(TLib.NetLib.NetLibServer)

-- Create multiple events
local events = {
    PlayerJoined = NetLibServer.RemoteEvent("PlayerJoined"),
    PlayerLeft = NetLibServer.RemoteEvent("PlayerLeft"),
    GameStarted = NetLibServer.RemoteEvent("GameStarted"),
    GameEnded = NetLibServer.RemoteEvent("GameEnded")
}

-- Set up event handlers with validation
events.PlayerJoined.OnServerEvent:Connect(function(player)
    if not player or not player:IsA("Player") then
        return
    end
    
    print(player.Name, "joined the game")
    events.PlayerJoined:FireAllClients(player.Name)
end)

events.GameStarted.OnServerEvent:Connect(function(player)
    if player then
        -- Only the triggering player gets this
        events.GameStarted:FireClient(player, "Game starting in 3 seconds")
    else
        -- Broadcast to all players
        events.GameStarted:FireAllClients("Game starting in 3 seconds")
    end
end)
```

### Client-Side Event Management
```lua
-- Client-side event management
local NetLibClient = require(TLib.NetLib.NetLibClient)

-- Create event handlers with cleanup
local eventConnections = {}

local function setupEvents()
    -- Player joined event
    local playerJoinedEvent = NetLibClient.RemoteEvent("PlayerJoined")
    table.insert(eventConnections, playerJoinedEvent.OnClientEvent:Connect(function(playerName)
        showNotification(playerName .. " joined the game")
    end))
    
    -- Game started event
    local gameStartedEvent = NetLibClient.RemoteEvent("GameStarted")
    table.insert(eventConnections, gameStartedEvent.OnClientEvent:Connect(function(message)
        startCountdown(message)
    end))
end

local function cleanupEvents()
    for _, connection in eventConnections do
        connection:Disconnect()
    end
    eventConnections = {}
end

-- Setup and cleanup
setupEvents()
game.Players.LocalPlayer.CharacterAdded:Connect(cleanupEvents)
```

### Error Handling and Validation
```lua
-- Robust networking with error handling
local NetLibClient = require(TLib.NetLib.NetLibClient)
local NetLibUtils = require(TLib.NetLib.NetLibUtils)

local function safeRemoteCall(remoteName, functionName, ...)
    local success, remote = pcall(function()
        if game:GetService("RunService").IsServer then
            return require(TLib.NetLib.NetLibServer)[functionName](remoteName)
        else
            return require(TLib.NetLib.NetLibClient)[functionName](remoteName)
        end
    end)
    
    if not success then
        warn("Failed to get remote:", remoteName)
        return nil
    end
    
    if not remote then
        warn("Remote not found:", remoteName)
        return nil
    end
    
    return remote
end

-- Usage
local chatEvent = safeRemoteCall("ChatMessage", "RemoteEvent")
if chatEvent then
    chatEvent:FireServer("Hello, world!")
end
```

### Network Optimization
```lua
-- Optimized batched remote calls
local NetLibServer = require(TLib.NetLib.NetLibServer)

local dataUpdateEvent = NetLibServer.RemoteEvent("DataUpdate")

-- Batch multiple updates into single event
local updateQueue = {}
local updateDebounce = false

local function queueUpdate(player, dataType, data)
    updateQueue[player] = updateQueue[player] or {}
    updateQueue[player][dataType] = data
    
    if not updateDebounce then
        updateDebounce = true
        task.delay(0.1, function() -- 100ms debounce
            for player, updates in updateQueue do
                dataUpdateEvent:FireClient(player, updates)
            end
            updateQueue = {}
            updateDebounce = false
        end)
    end
end

-- Usage
queueUpdate(player, "health", 100)
queueUpdate(player, "mana", 50)
queueUpdate(player, "position", Vector3.new(0, 0, 0))
-- All updates sent in single event after 100ms
```

## Best Practices

### Remote Naming Conventions
```lua
-- Use descriptive and consistent naming
local RemoteEvents = {
    PlayerAction = "PlayerAction",
    ChatMessage = "ChatMessage",
    GameUpdate = "GameUpdate",
    UIUpdate = "UIUpdate"
}

local RemoteFunctions = {
    GetData = "GetData",
    SaveData = "SaveData",
    ValidateAction = "ValidateAction"
}
```

### Error Handling
```lua
-- Always validate remote objects
local function getRemoteEvent(name)
    local remote = NetLibClient.RemoteEvent(name)
    if not remote then
        warn("Remote event not found:", name)
        return nil
    end
    return remote
end

-- Use try-catch for remote calls
local function safeRemoteCall(remote, ...)
    local success, result = pcall(function()
        return remote:FireServer(...)
    end)
    
    if not success then
        warn("Remote call failed:", result)
        return false
    end
    
    return true
end
```

### Performance Optimization
```lua
-- Cache remote objects
local RemoteCache = {}

local function getCachedRemote(name, type)
    if not RemoteCache[name] then
        if type == "Event" then
            RemoteCache[name] = NetLibClient.RemoteEvent(name)
        elseif type == "Function" then
            RemoteCache[name] = NetLibClient.RemoteFunction(name)
        end
    end
    return RemoteCache[name]
end

-- Usage
local chatEvent = getCachedRemote("ChatMessage", "Event")
chatEvent:FireServer("Hello!")
```

## Dependencies

- Standard Roblox APIs: `RemoteEvent`, `RemoteFunction`, `Instance.new()`
- [`PromiseLib`](TLib/PromiseLib/init.luau): Used for async operations in NetLibUtils

## Performance Characteristics

- **Remote Creation**: O(1) for existing remotes, O(n) for new remotes
- **Event Firing**: Optimized for batch operations
- **Memory Usage**: Minimal overhead per remote object
- **Connection Management**: Efficient cleanup and resource management

## Integration

NetLib integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for networked data operations
- Combine with [`PromiseLib`](TLib/PromiseLib/init.luau) for async networking
- Pair with [`BatchLib`](TLib/BatchLib/init.luau) for batched network operations