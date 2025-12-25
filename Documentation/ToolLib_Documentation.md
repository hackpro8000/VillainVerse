# ToolLib Documentation

## Overview
ToolLib provides comprehensive tool encapsulation and management systems for player tools. It offers advanced tool lifecycle management, event handling, and utility functions for robust tool systems.

## Core Components

### ToolEncapsulator Class
The main tool management system that encapsulates and manages player tools.

**Location**: [`TLib/ToolLib/ToolEncapsulator.luau`](TLib/ToolLib/ToolEncapsulator.luau)

**Key Features**:
- Automatic tool detection and encapsulation
- Player-specific tool management
- Tool lifecycle event handling
- Equipped/unequipped state tracking
- Character and backpack integration
- Type-safe tool operations

**API Reference**:

#### Constructor
```lua
local ToolLib = require(TLib.ToolLib)
local encapsulator = ToolLib.Encapsulator()
```

#### Methods

**Encapsulate()**
- Starts the tool encapsulation system
- Automatically detects and manages tools for all players
- Usage: `encapsulator:Encapsulate()`

**GetEncapsulatedTools()**
- Gets all currently encapsulated tools
- Returns: Table of tool instances
- Usage: `local tools = encapsulator:GetEncapsulatedTools()`

#### Events

**OnToolAdded**
- Fires when a new tool is added to a player
- Callback signature: `(player: Player, tool: Tool) -> ()`
- Usage: `encapsulator.OnToolAdded:Connect(function(player, tool) ... end)`

**OnToolRemoved**
- Fires when a tool is removed from a player
- Callback signature: `(player: Player, tool: Tool) -> ()`
- Usage: `encapsulator.OnToolRemoved:Connect(function(player, tool) ... end)`

**OnToolEquipped**
- Fires when a tool is equipped by a player
- Callback signature: `(player: Player, tool: Tool) -> ()`
- Usage: `encapsulator.OnToolEquipped:Connect(function(player, tool) ... end)`

**OnToolUnequipped**
- Fires when a tool is unequipped by a player
- Callback signature: `(player: Player, tool: Tool) -> ()`
- Usage: `encapsulator.OnToolUnequipped:Connect(function(player, tool) ... end)`

### ToolEncapsulationRequest Class
Handles tool encapsulation requests with approval/denial system.

**Location**: [`TLib/ToolLib/ToolEncapsulationRequest.luau`](TLib/ToolLib/ToolEncapsulationRequest.luau)

**Key Features**:
- Tool encapsulation request management
- Approval/denial system for tool handling
- Player and tool instance tracking

**API Reference**:

#### Constructor
```lua
local ToolEncapsulationRequest = require(TLib.ToolLib.ToolEncapsulationRequest)
local request = ToolEncapsulationRequest.new(player, toolInstance)
```

#### Methods

**Deny()**
- Denies the tool encapsulation request
- Usage: `request:Deny()`

**WasAllowed()**
- Checks if the request was allowed
- Returns: Boolean indicating if allowed
- Usage: `local allowed = request:WasAllowed()`

### ToolLibUtils Module
Utility functions for tool management and player interaction.

**Location**: [`TLib/ToolLib/ToolLibUtils.luau`](TLib/ToolLib/ToolLibUtils.luau)

**Key Features**:
- Player tool retrieval and management
- Tool state checking (equipped/unequipped)
- Player ownership verification

**API Reference**:

#### Functions

**getPlayerTool(player)**
- Gets the currently equipped tool for a player
- Parameters:
  - `player`: The player to check
- Returns: Tool instance or nil
- Usage: `local tool = ToolLibUtils.getPlayerTool(player)`

**getPlayerOwnedTools(player)**
- Gets all tools owned by a player (backpack + equipped)
- Parameters:
  - `player`: The player to check
- Returns: Array of Tool instances
- Usage: `local tools = ToolLibUtils.getPlayerOwnedTools(player)`

**isEquipped(toolInstance)**
- Checks if a tool is currently equipped
- Parameters:
  - `toolInstance`: The tool to check
- Returns: Boolean indicating equipped state
- Usage: `local equipped = ToolLibUtils.isEquipped(tool)`

**getPlayer(toolInstance)**
- Gets the player who owns a tool
- Parameters:
  - `toolInstance`: The tool to check
- Returns: Player instance or nil
- Usage: `local player = ToolLibUtils.getPlayer(tool)`

### ToolLibEvents Module
Event system for tool lifecycle management.

**Location**: [`TLib/ToolLib/ToolLibEvents.luau`](TLib/ToolLib/ToolLibEvents.luau)

**Key Features**:
- Tool encapsulation event handling
- Tool destruction event management
- Ordered signal integration for predictable event handling

**API Reference**:

#### Events

**OnEncapsulate**
- Fires when a tool is about to be encapsulated
- Callback signature: `(toolEncapsulationRequest: ToolEncapsulationRequest) -> ()`
- Usage: `ToolLibEvents.OnEncapsulate:Connect(function(request) ... end)`

**OnDestroying**
- Fires when a tool is about to be destroyed
- Callback signature: `(toolInstance: Tool) -> ()`
- Usage: `ToolLibEvents.OnDestroying:Connect(function(tool) ... end)`

## Type Definitions

**Location**: [`TLib/ToolLib/ToolLibTypes.luau`](TLib/ToolLib/ToolLibTypes.luau)

### ToolData
```lua
export type ToolData = {
    Player : Player,
    Equipped : boolean,
}
```

### ToolEncapsulator
```lua
export type ToolEncapsulator = setmetatable<{
    _cleaner : typeof(CleanerLib.Cleaner()),
    _playerWaste : typeof(CleanerLib.Cleaner()),
    _encapsulatedTools : {[Tool] : boolean?},
    
    OnToolAdded : OrderedSignalTypes.OrderedSignal<(player : Player, toolInstance : Tool) -> ()>,
    OnToolRemoved : OrderedSignalTypes.OrderedSignal<(player : Player, toolInstance : Tool) -> ()>,
    OnToolEquipped : OrderedSignalTypes.OrderedSignal<(player : Player, toolInstance : Tool) -> ()>,
    OnToolUnequipped : OrderedSignalTypes.OrderedSignal<(player : Player, toolInstance : Tool) -> ()>,
}, ToolEncapsulatorMT>
```

## Usage Examples

### Basic Tool Management
```lua
local ToolLib = require(TLib.ToolLib)
local encapsulator = ToolLib.Encapsulator()

-- Start tool management
encapsulator:Encapsulate()

-- Listen for tool events
encapsulator.OnToolAdded:Connect(function(player, tool)
    print(player.Name, "received tool:", tool.Name)
    
    -- Setup tool-specific logic
    setupToolLogic(tool)
end)

encapsulator.OnToolEquipped:Connect(function(player, tool)
    print(player.Name, "equipped tool:", tool.Name)
    
    -- Activate tool abilities
    activateTool(tool)
end)

encapsulator.OnToolUnequipped:Connect(function(player, tool)
    print(player.Name, "unequipped tool:", tool.Name)
    
    -- Deactivate tool abilities
    deactivateTool(tool)
end)

encapsulator.OnToolRemoved:Connect(function(player, tool)
    print(player.Name, "lost tool:", tool.Name)
    
    -- Cleanup tool resources
    cleanupTool(tool)
end)
```

### Tool Encapsulation with Approval
```lua
local ToolLib = require(TLib.ToolLib)
local ToolLibEvents = require(TLib.ToolLib.ToolLibEvents)

-- Handle tool encapsulation requests
ToolLibEvents.OnEncapsulate:Connect(function(request)
    local player = request.Player
    local tool = request.ToolInstance
    
    -- Check if tool should be encapsulated
    if shouldEncapsulateTool(tool) then
        -- Allow encapsulation
        print("Encapsulating tool:", tool.Name, "for player:", player.Name)
    else
        -- Deny encapsulation
        request:Deny()
        print("Denied encapsulation for tool:", tool.Name)
    end
end)

-- Handle tool destruction
ToolLibEvents.OnDestroying:Connect(function(tool)
    print("Tool about to be destroyed:", tool.Name)
    
    -- Cleanup tool-specific resources
    cleanupToolResources(tool)
end)
```

### Player Tool Management
```lua
local ToolLibUtils = require(TLib.ToolLib.ToolLibUtils)

-- Get player's current tool
local function handlePlayerAction(player)
    local currentTool = ToolLibUtils.getPlayerTool(player)
    
    if currentTool then
        print(player.Name, "is using tool:", currentTool.Name)
        useTool(currentTool, player)
    else
        print(player.Name, "has no equipped tool")
        showNoToolMessage(player)
    end
end

-- Check all player tools
local function checkPlayerInventory(player)
    local tools = ToolLibUtils.getPlayerOwnedTools(player)
    
    print(player.Name, "has", #tools, "tools:")
    for _, tool in tools do
        local equipped = ToolLibUtils.isEquipped(tool)
        print("  -", tool.Name, equipped and "(equipped)" or "(in backpack)")
    end
end

-- Monitor tool usage
game.Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        -- Check inventory when character spawns
        checkPlayerInventory(player)
    end)
end)
```

### Advanced Tool System
```lua
local ToolLib = require(TLib.ToolLib)

-- Create advanced tool management system
local ToolSystem = {}
ToolSystem.__index = ToolSystem

function ToolSystem.new()
    local self = setmetatable({}, ToolSystem)
    
    self.encapsulator = ToolLib.Encapsulator()
    self.toolData = {} -- Store tool-specific data
    
    -- Setup event handlers
    self:setupEventHandlers()
    
    return self
end

function ToolSystem:setupEventHandlers()
    -- Tool added event
    self.encapsulator.OnToolAdded:Connect(function(player, tool)
        self:initializeTool(tool, player)
    end)
    
    -- Tool equipped event
    self.encapsulator.OnToolEquipped:Connect(function(player, tool)
        self:activateTool(tool, player)
    end)
    
    -- Tool unequipped event
    self.encapsulator.OnToolUnequipped:Connect(function(player, tool)
        self:deactivateTool(tool, player)
    end)
    
    -- Tool removed event
    self.encapsulator.OnToolRemoved:Connect(function(player, tool)
        self:cleanupTool(tool)
    end)
end

function ToolSystem:initializeTool(tool, player)
    -- Store tool data
    self.toolData[tool] = {
        owner = player,
        equipped = false,
        cooldown = 0,
        level = 1
    }
    
    -- Setup tool-specific properties
    tool:GetPropertyChangedSignal("Name"):Connect(function()
        print("Tool name changed:", tool.Name)
    end)
    
    print("Initialized tool:", tool.Name, "for", player.Name)
end

function ToolSystem:activateTool(tool, player)
    local data = self.toolData[tool]
    if data then
        data.equipped = true
        data.lastUsed = tick()
        
        -- Activate tool abilities
        self:enableToolAbilities(tool)
        
        print("Activated tool:", tool.Name, "for", player.Name)
    end
end

function ToolSystem:deactivateTool(tool, player)
    local data = self.toolData[tool]
    if data then
        data.equipped = false
        
        -- Deactivate tool abilities
        self:disableToolAbilities(tool)
        
        print("Deactivated tool:", tool.Name, "for", player.Name)
    end
end

function ToolSystem:cleanupTool(tool)
    -- Cleanup tool resources
    self:disableToolAbilities(tool)
    
    -- Remove tool data
    self.toolData[tool] = nil
    
    print("Cleaned up tool:", tool.Name)
end

function ToolSystem:enableToolAbilities(tool)
    -- Implement tool-specific abilities
    if tool.Name == "Sword" then
        self:enableSwordAbilities(tool)
    elseif tool.Name == "Bow" then
        self:enableBowAbilities(tool)
    end
end

function ToolSystem:disableToolAbilities(tool)
    -- Disable tool abilities
    -- Implementation depends on tool type
end

-- Start the tool system
local toolSystem = ToolSystem.new()
toolSystem.encapsulator:Encapsulate()
```

### Tool Utility Functions
```lua
local ToolLibUtils = require(TLib.ToolLib.ToolLibUtils)

-- Check if player can use tool
function canUseTool(player, tool)
    -- Check if player owns the tool
    local playerTools = ToolLibUtils.getPlayerOwnedTools(player)
    local hasTool = false
    for _, playerTool in playerTools do
        if playerTool == tool then
            hasTool = true
            break
        end
    end
    
    if not hasTool then
        return false, "Player does not own this tool"
    end
    
    -- Check if tool is equipped
    if not ToolLibUtils.isEquipped(tool) then
        return false, "Tool is not equipped"
    end
    
    return true
end

-- Find tool by name
function findPlayerTool(player, toolName)
    local tools = ToolLibUtils.getPlayerOwnedTools(player)
    
    for _, tool in tools do
        if tool.Name == toolName then
            return tool
        end
    end
    
    return nil
end

-- Tool cooldown management
local toolCooldowns = {}

function setToolCooldown(tool, cooldownTime)
    toolCooldowns[tool] = tick() + cooldownTime
end

function getToolCooldownRemaining(tool)
    local cooldownEnd = toolCooldowns[tool]
    if not cooldownEnd then
        return 0
    end
    
    local remaining = cooldownEnd - tick()
    return math.max(0, remaining)
end

function isToolOnCooldown(tool)
    return getToolCooldownRemaining(tool) > 0
end
```

## Implementation Details

### Tool Detection System
- Automatically detects tools in player characters and backpacks
- Monitors CharacterAdded and ChildAdded events
- Handles both equipped and stored tools
- Efficient tool tracking with minimal performance impact

### Event Management
- Uses OrderedSignal for predictable event execution
- Proper cleanup of event connections
- Thread-safe event handling
- Memory-efficient event system

### Player Integration
- Seamless integration with player lifecycle
- Automatic cleanup when players leave
- Character respawn handling
- Backpack management

### Performance Optimization
- Efficient tool lookup and tracking
- Minimal memory overhead per tool
- Optimized event handling
- Smart cleanup and resource management

## Best Practices

### Tool System Design
```lua
-- Use consistent tool naming
local ToolTypes = {
    WEAPON = "Weapon",
    UTILITY = "Utility",
    CONSUMABLE = "Consumable"
}

-- Implement tool interfaces
local ToolInterface = {
    activate = function(tool, player) end,
    deactivate = function(tool, player) end,
    use = function(tool, player, target) end,
    cooldown = function(tool, time) end
}
```

### Event Handling
```lua
-- Always clean up tool resources
encapsulator.OnToolRemoved:Connect(function(player, tool)
    -- Cleanup tool-specific resources
    cleanupToolEffects(tool)
    cleanupToolConnections(tool)
    
    -- Remove from tracking systems
    removeToolFromSystems(tool)
end)

-- Use proper error handling
encapsulator.OnToolEquipped:Connect(function(player, tool)
    local success, err = pcall(function()
        activateTool(tool, player)
    end)
    
    if not success then
        warn("Failed to activate tool:", err)
    end
end)
```

### Tool State Management
```lua
-- Track tool state properly
local toolStates = {}

function updateToolState(tool, state)
    toolStates[tool] = {
        state = state,
        timestamp = tick(),
        player = ToolLibUtils.getPlayer(tool)
    }
end

function getToolState(tool)
    return toolStates[tool]
end
```

## Dependencies

- [`CleanerLib`](TLib/CleanerLib/init.luau): Used for resource cleanup
- [`OrderedSignal`](TLib/OrderedSignal/init.luau): Used for event handling

## Performance Characteristics

- **Tool Detection**: O(1) for existing tools, O(n) for new players
- **Event Handling**: O(1) for event firing
- **Memory Usage**: Minimal overhead per tool
- **Cleanup**: Efficient resource disposal

## Integration

ToolLib integrates seamlessly with other TLib modules:
- Use with [`CleanerLib`](TLib/CleanerLib/init.luau) for tool resource management
- Combine with [`OrderedSignal`](TLib/OrderedSignal/init.luau) for event handling
- Pair with [`DataLib`](TLib/DataLib/init.luau) for tool data management