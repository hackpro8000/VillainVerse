# StreamingLib Documentation

## Overview
StreamingLib provides asset streaming and loading management for optimized game performance in Roblox. It handles dynamic asset loading, instance management, and efficient resource distribution between server and client.

## Core Components

### Server-Side Streaming
**Location**: [`TLib/StreamingLib/server.luau`](TLib/StreamingLib/server.luau)

**Key Features**:
- Instance streaming management for clients
- Data relationship tracking for instances
- Existence queries for streamed assets
- Automatic ID generation and management
- Client-specific streaming control

**API Reference**:

#### Functions

**addDataToInstance(instance, discriminator, data)**
- Associates data with a specific instance
- Parameters:
  - `instance`: The instance to associate data with
  - `discriminator`: Unique identifier for the data type
  - `data`: The data to associate
- Usage: `StreamingLibServer.addDataToInstance(part, "health", 100)`

**existsOnClient(player, instances)**
- Checks if instances are streamed to a specific player
- Parameters:
  - `player`: The player to check
  - `instances`: Array of instances to check
- Returns: Boolean indicating if all instances exist on client
- Usage: `local exists = StreamingLibServer.existsOnClient(player, {part1, part2})`

**untilExistsOnClient(player, instances, maxAttempts)**
- Waits until instances are streamed to a player
- Parameters:
  - `player`: The player to wait for
  - `instances`: Array of instances to wait for
  - `maxAttempts`: Maximum number of attempts (default: infinite)
- Returns: Boolean indicating success
- Usage: `StreamingLibServer.untilExistsOnClient(player, instances, 10)`

**getID(instance)**
- Gets or generates a streaming ID for an instance
- Parameters:
  - `instance`: The instance to get ID for
- Returns: String streaming ID
- Usage: `local id = StreamingLibServer.getID(part)`

**getInstance(streamingLibID)**
- Gets an instance by its streaming ID
- Parameters:
  - `streamingLibID`: The streaming ID
- Returns: Instance or nil
- Usage: `local instance = StreamingLibServer.getInstance(id)`

### Client-Side Streaming
**Location**: [`TLib/StreamingLib/client.luau`](TLib/StreamingLib/client.luau)

**Key Features**:
- Instance retrieval and waiting
- Automatic instance discovery via CollectionService
- Promise-based instance loading
- Instance memory management

**API Reference**:

#### Functions

**getInstance(streamingLibID)**
- Gets an instance by its streaming ID
- Parameters:
  - `streamingLibID`: The streaming ID
- Returns: Instance or nil
- Usage: `local instance = StreamingLibClient.getInstance(id)`

**awaitInstance(streamingLibID)**
- Returns a promise that resolves when instance is available
- Parameters:
  - `streamingLibID`: The streaming ID
- Returns: Promise object
- Usage: `StreamingLibClient.awaitInstance(id):andThen(function(instance) ... end)`

## StreamingLibTag
**Location**: [`TLib/StreamingLib/StreamingLibTag.luau`](TLib/StreamingLib/StreamingLibTag.luau)

**Purpose**: Simple tag system for identifying streamed instances.

## Usage Examples

### Basic Instance Streaming
```lua
-- Server-side setup
local StreamingLibServer = require(TLib.StreamingLib)

-- Create instances to stream
local building = Instance.new("Part")
building.Name = "Building"
building.Parent = workspace

-- Add streaming ID
local buildingID = StreamingLibServer.getID(building)

-- Add associated data
StreamingLibServer.addDataToInstance(building, "health", 1000)
StreamingLibServer.addDataToInstance(building, "owner", "Player1")

-- Client-side access
local StreamingLibClient = require(TLib.StreamingLib)

-- Get instance by ID
local building = StreamingLibClient.getInstance(buildingID)
if building then
    print("Building found:", building.Name)
else
    -- Wait for instance to be streamed
    StreamingLibClient.awaitInstance(buildingID)
        :andThen(function(instance)
            print("Building loaded:", instance.Name)
        end)
        :catch(function(error)
            print("Failed to load building:", error)
        end)
end
```

### Dynamic Asset Loading
```lua
-- Server-side dynamic streaming
local StreamingLibServer = require(TLib.StreamingLib)

-- Function to stream assets to player
local function streamAssetsToPlayer(player, assets)
    for _, asset in assets do
        -- Ensure asset has streaming ID
        local id = StreamingLibServer.getID(asset)
        
        -- Add relevant data
        StreamingLibServer.addDataToInstance(asset, "playerSpecific", {
            playerId = player.UserId,
            permissions = "view"
        })
        
        -- Wait for asset to be available on client
        StreamingLibServer.untilExistsOnClient(player, {asset}, 5)
            :andThen(function()
                print("Asset streamed to", player.Name)
            end)
            :catch(function()
                print("Failed to stream asset to", player.Name)
            end)
    end
end

-- Stream when player enters area
game:GetService("Workspace").Touched:Connect(function(hit)
    local player = game.Players:GetPlayerFromCharacter(hit.Parent)
    if player then
        local nearbyAssets = getNearbyAssets(player.Character.PrimaryPart.Position)
        streamAssetsToPlayer(player, nearbyAssets)
    end
end)
```

### Data-Driven Streaming
```lua
-- Server-side data association
local StreamingLibServer = require(TLib.StreamingLib)

-- Create interactive objects with data
local function createInteractiveObject(position, objectType, data)
    local obj = Instance.new("Part")
    obj.Position = position
    obj.Name = objectType
    
    -- Add streaming ID
    local id = StreamingLibServer.getID(obj)
    
    -- Add object-specific data
    StreamingLibServer.addDataToInstance(obj, "type", objectType)
    StreamingLibServer.addDataToInstance(obj, "interactive", true)
    StreamingLibServer.addDataToInstance(obj, "data", data)
    
    obj.Parent = workspace
    return obj
end

-- Create various objects
createInteractiveObject(Vector3.new(0, 0, 0), "Chest", {loot = {"Gold", "Sword"}})
createInteractiveObject(Vector3.new(10, 0, 0), "Door", {locked = true, key = "key123"})
createInteractiveObject(Vector3.new(20, 0, 0), "NPC", {dialogue = "Hello traveler!"})

-- Client-side data retrieval
local StreamingLibClient = require(TLib.StreamingLib)

-- Function to get object data
local function getObjectData(objectId, dataType)
    local obj = StreamingLibClient.getInstance(objectId)
    if not obj then
        return nil
    end
    
    -- This would need additional implementation for data retrieval
    -- Currently StreamingLib focuses on instance management
    return obj:GetAttribute(dataType)
end
```

### Streaming with Promises
```lua
-- Advanced streaming with promise chains
local StreamingLibServer = require(TLib.StreamingLib)
local PromiseLib = require(TLib.PromiseLib)

-- Function to stream multiple assets with dependencies
local function streamComplexScene(player, sceneData)
    return PromiseLib.new(function(resolve, reject)
        local assets = {}
        
        -- Create base terrain
        local terrain = createTerrain(sceneData.terrain)
        table.insert(assets, terrain)
        
        -- Stream terrain first
        StreamingLibServer.untilExistsOnClient(player, {terrain}, 10)
            :andThen(function()
                -- Create buildings after terrain
                local buildings = createBuildings(sceneData.buildings, terrain)
                for _, building in buildings do
                    table.insert(assets, building)
                end
                
                -- Wait for all buildings
                return PromiseLib.new(function(buildingResolve)
                    local buildingPromises = {}
                    for _, building in buildings do
                        table.insert(buildingPromises, 
                            StreamingLibServer.untilExistsOnClient(player, {building}, 5)
                        )
                    end
                    
                    -- Wait for all buildings
                    waitForAll(buildingPromises):andThen(buildingResolve)
                end)
            end)
            :andThen(function()
                -- Create NPCs after buildings
                local npcs = createNPCs(sceneData.npcs)
                for _, npc in npcs do
                    table.insert(assets, npc)
                end
                
                resolve(assets)
            end)
            :catch(reject)
    end)
end

-- Usage
streamComplexScene(player, sceneConfig)
    :andThen(function(assets)
        print("Scene loaded with", #assets, "assets")
    end)
    :catch(function(error)
        print("Failed to load scene:", error)
    end)
```

### Instance Lifecycle Management
```lua
-- Server-side instance lifecycle
local StreamingLibServer = require(TLib.StreamingLib)

-- Track instance lifecycle
local function setupInstanceLifecycle(instance)
    local id = StreamingLibServer.getID(instance)
    
    -- Add creation timestamp
    StreamingLibServer.addDataToInstance(instance, "created", os.time())
    
    -- Setup cleanup on removal
    instance.AncestryChanged:Connect(function()
        if not instance.Parent then
            -- Instance was removed
            StreamingLibServer.addDataToInstance(instance, "removed", os.time())
            print("Instance removed:", id)
        end
    end)
end

-- Client-side instance monitoring
local StreamingLibClient = require(TLib.StreamingLib)

-- Monitor instance availability
local function monitorInstance(instanceId, callback)
    local instance = StreamingLibClient.getInstance(instanceId)
    
    if instance then
        callback(instance, "available")
    else
        StreamingLibClient.awaitInstance(instanceId)
            :andThen(function(instance)
                callback(instance, "loaded")
            end)
            :catch(function()
                callback(nil, "failed")
            end)
    end
end
```

## Implementation Details

### ID Management
- Uses HttpService:GenerateGUID() for unique ID generation
- Automatic tagging with StreamingLibTag
- Efficient ID-to-instance mapping

### Data Relationships
- Server-side data storage in __relatedData__ table
- Discriminator-based data organization
- Automatic cleanup on instance removal

### Performance Optimization
- Efficient instance discovery using CollectionService
- Minimal network overhead for existence queries
- Optimized data retrieval and storage

### Error Handling
- Graceful handling of missing instances
- Timeout handling for streaming operations
- Proper cleanup of removed instances

## Best Practices

### Streaming Strategy
```lua
-- Stream assets based on player proximity
local function streamBasedOnProximity(player, allAssets)
    local character = player.Character or player.CharacterAdded:Wait()
    local position = character.PrimaryPart.Position
    
    -- Get nearby assets
    local nearbyAssets = {}
    for _, asset in allAssets do
        if (asset.Position - position).magnitude < 100 then
            table.insert(nearbyAssets, asset)
        end
    end
    
    -- Stream nearby assets
    for _, asset in nearbyAssets do
        StreamingLibServer.untilExistsOnClient(player, {asset}, 5)
    end
end
```

### Data Management
```lua
-- Organize data with clear discriminators
local DataTypes = {
    Health = "health",
    Owner = "owner",
    Interactive = "interactive",
    Loot = "loot",
    Dialogue = "dialogue"
}

-- Add structured data
StreamingLibServer.addDataToInstance(instance, DataTypes.Health, 100)
StreamingLibServer.addDataToInstance(instance, DataTypes.Owner, player.UserId)
StreamingLibServer.addDataToInstance(instance, DataTypes.Interactive, true)
```

### Error Handling
```lua
-- Robust streaming with error handling
local function safeStreamToPlayer(player, instance)
    return StreamingLibServer.untilExistsOnClient(player, {instance}, 10)
        :andThen(function()
            print("Successfully streamed to", player.Name)
        end)
        :catch(function()
            warn("Failed to stream to", player.Name)
            -- Retry logic or fallback
        end)
end
```

## Dependencies

- Standard Roblox APIs: `CollectionService`, `HttpService`, `Instance`
- [`PromiseLib`](TLib/PromiseLib/init.luau): Used for async operations (client-side)

## Performance Characteristics

- **Instance Discovery**: O(1) for ID-based lookup
- **Streaming**: Depends on network conditions and asset size
- **Memory Usage**: Minimal overhead per streamed instance
- **Data Storage**: Efficient discriminator-based organization

## Integration

StreamingLib integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for complex data relationships
- Combine with [`PromiseLib`](TLib/PromiseLib/init.luau) for async streaming
- Pair with [`NetLib`](TLib/NetLib/init.luau) for custom streaming protocols