# InputLib Documentation

## Overview
InputLib provides advanced input management with context-based input handling for Roblox games. It offers a sophisticated system for managing player inputs across different game states and contexts.

## Core Components

### Context Management System
InputLib uses a context-based approach to manage different input states and behaviors.

**Location**: [`TLib/InputLib/init.luau`](TLib/InputLib/init.luau)

**Key Features**:
- Context-based input handling for different game states
- Action mapping and input binding system
- Input state tracking and management
- Type-safe input operations
- Fold-based context enabling/disabling

**API Reference**:

#### Functions

**addContext(contextName)**
- Creates a new input context
- Parameters:
  - `contextName`: String identifier for the context
- Usage: `InputLib.addContext("gameplay")`

**removeContext(contextName)**
- Removes an existing input context
- Parameters:
  - `contextName`: String identifier of the context to remove
- Usage: `InputLib.removeContext("gameplay")`

**getContext(contextName)**
- Gets an existing input context
- Parameters:
  - `contextName`: String identifier of the context
- Returns: Context object or nil
- Usage: `local context = InputLib.getContext("gameplay")`

**addAction(contextName, actionName, action)**
- Adds an action to a specific context
- Parameters:
  - `contextName`: String identifier of the target context
  - `actionName`: String identifier for the action
  - `action`: Action object with input configuration
- Usage: `InputLib.addAction("gameplay", "jump", jumpAction)`

**removeAction(contextName, actionName)**
- Removes an action from a context
- Parameters:
  - `contextName`: String identifier of the target context
  - `actionName`: String identifier of the action to remove
- Usage: `InputLib.removeAction("gameplay", "jump")`

## Type Definitions

**Location**: [`TLib/InputLib/InputLibTypes.luau`](TLib/InputLib/InputLibTypes.luau)

### Context
```lua
export type Context = {
    Enabled : DataLibTypes.Fold,
    Actions : {
        [string] : Action
    }
}
```
Represents an input context with enabled state and action mappings.

### Action
```lua
export type Action = {
    Enabled : DataLibTypes.Fold,
}
```
Represents an input action with enabled state.

### addActionToContext
```lua
export type addActionToContext<C = Context, A0 = string, A1 = Action> = C & {
    Actions : {
        [A0] : A1
    }
}
```
Type helper for adding actions to contexts.

## Usage Examples

### Basic Context Setup
```lua
local InputLib = require(TLib.InputLib)

-- Create input contexts
InputLib.addContext("gameplay")
InputLib.addContext("menu")
InputLib.addContext("cinematic")

-- Define actions
local jumpAction = {
    InputType = Enum.UserInputType.Keyboard,
    KeyCode = Enum.KeyCode.Space,
    Enabled = DataLib.Fold(true) -- Always enabled in this context
}

local moveAction = {
    InputType = Enum.UserInputType.Keyboard,
    KeyCodes = {Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D},
    Enabled = DataLib.Fold(true)
}

-- Add actions to contexts
InputLib.addAction("gameplay", "jump", jumpAction)
InputLib.addAction("gameplay", "move", moveAction)

-- Remove actions when not needed
InputLib.removeAction("gameplay", "jump")
```

### Context Switching
```lua
local InputLib = require(TLib.InputLib)

-- Switch between contexts based on game state
local function setGameContext(contextName)
    -- Disable all contexts
    local gameplayContext = InputLib.getContext("gameplay")
    local menuContext = InputLib.getContext("menu")
    local cinematicContext = InputLib.getContext("cinematic")
    
    if gameplayContext then
        gameplayContext.Enabled:SetCondition("active", false)
    end
    if menuContext then
        menuContext.Enabled:SetCondition("active", false)
    end
    if cinematicContext then
        cinematicContext.Enabled:SetCondition("active", false)
    end
    
    -- Enable target context
    local targetContext = InputLib.getContext(contextName)
    if targetContext then
        targetContext.Enabled:SetCondition("active", true)
    end
end

-- Usage
setGameContext("gameplay") -- Enable gameplay inputs
setGameContext("menu")     -- Enable menu inputs
setGameContext("cinematic") -- Disable most inputs for cutscenes
```

### Dynamic Action Management
```lua
local InputLib = require(TLib.InputLib)

-- Create context for vehicle driving
InputLib.addContext("driving")

-- Define vehicle-specific actions
local accelerateAction = {
    InputType = Enum.UserInputType.Keyboard,
    KeyCode = Enum.KeyCode.W,
    Enabled = DataLib.Fold(true)
}

local brakeAction = {
    InputType = Enum.UserInputType.Keyboard,
    KeyCode = Enum.KeyCode.S,
    Enabled = DataLib.Fold(true)
}

-- Add actions when entering vehicle
local function enterVehicle()
    InputLib.addAction("driving", "accelerate", accelerateAction)
    InputLib.addAction("driving", "brake", brakeAction)
    setGameContext("driving")
end

-- Remove actions when exiting vehicle
local function exitVehicle()
    InputLib.removeAction("driving", "accelerate")
    InputLib.removeAction("driving", "brake")
    setGameContext("gameplay")
end
```

### Conditional Input Enabling
```lua
local InputLib = require(TLib.InputLib)
local DataLib = require(TLib.DataLib)

-- Create context with conditional enabling
InputLib.addContext("combat")

local attackAction = {
    InputType = Enum.UserInputType.MouseButton1,
    Enabled = DataLib.Fold(false) -- Initially disabled
}

InputLib.addAction("combat", "attack", attackAction)

-- Enable attack when player has weapon
local function onWeaponEquipped()
    local combatContext = InputLib.getContext("combat")
    local attackAction = combatContext.Actions.attack
    
    attackAction.Enabled:SetCondition("hasWeapon", true)
end

-- Disable attack when weapon is unequipped
local function onWeaponUnequipped()
    local combatContext = InputLib.getContext("combat")
    local attackAction = combatContext.Actions.attack
    
    attackAction.Enabled:SetCondition("hasWeapon", false)
end
```

### Input State Monitoring
```lua
local InputLib = require(TLib.InputLib)

-- Monitor input context changes
local function monitorInputState()
    local gameplayContext = InputLib.getContext("gameplay")
    
    if gameplayContext then
        gameplayContext.Enabled.OnChange:Connect(function(enabled)
            if enabled then
                print("Gameplay inputs enabled")
            else
                print("Gameplay inputs disabled")
            end
        end)
    end
end

-- Monitor individual action changes
local function monitorActionState()
    local gameplayContext = InputLib.getContext("gameplay")
    
    if gameplayContext and gameplayContext.Actions.jump then
        gameplayContext.Actions.jump.Enabled.OnChange:Connect(function(enabled)
            if enabled then
                print("Jump action enabled")
            else
                print("Jump action disabled")
            end
        end)
    end
end
```

### Complex Input Contexts
```lua
local InputLib = require(TLib.InputLib)
local DataLib = require(TLib.DataLib)

-- Create context with multiple conditions
InputLib.addContext("stealth")

local sneakAction = {
    InputType = Enum.UserInputType.Keyboard,
    KeyCode = Enum.KeyCode.LeftShift,
    Enabled = DataLib.Fold(false)
}

local hideAction = {
    InputType = Enum.UserInputType.Keyboard,
    KeyCode = Enum.KeyCode.C,
    Enabled = DataLib.Fold(false)
}

InputLib.addAction("stealth", "sneak", sneakAction)
InputLib.addAction("stealth", "hide", hideAction)

-- Enable stealth context based on multiple conditions
local stealthFold = DataLib.Fold(false)
stealthFold:SetCondition("inShadow", false)
stealthFold:SetCondition("enemyNotLooking", true)
stealthFold:SetCondition("hasStealthSuit", true)

local stealthContext = InputLib.getContext("stealth")
stealthContext.Enabled = stealthFold

-- Update conditions dynamically
game:GetService("RunService").Heartbeat:Connect(function()
    local player = game.Players.LocalPlayer
    local character = player.Character
    
    if character then
        -- Check if in shadow
        local isInShadow = checkIfInShadow(character)
        stealthFold:SetCondition("inShadow", isInShadow)
        
        -- Check if enemy is looking
        local enemyNotLooking = checkEnemyLineOfSight(character)
        stealthFold:SetCondition("enemyNotLooking", enemyNotLooking)
    end
end)
```

## Implementation Details

### Context Hierarchy
- Contexts operate independently with their own action sets
- Context enabling/disabling is managed through Fold objects
- Multiple contexts can be active simultaneously
- Action precedence can be managed through context priority

### Input Processing
- Input events are routed to active contexts
- Actions are processed in the order they were added
- Enabled state is checked before action execution
- Type-safe input validation prevents errors

### Memory Management
- Automatic cleanup of removed contexts and actions
- Efficient storage of input mappings
- Minimal memory overhead per context

### Performance Optimization
- Fast context switching with minimal overhead
- Efficient action lookup and execution
- Optimized input event handling

## Best Practices

1. **Context Design**: Create specific contexts for different game states
2. **Action Organization**: Group related actions within appropriate contexts
3. **State Management**: Use Fold objects for dynamic enabling/disabling
4. **Cleanup**: Always remove contexts and actions when no longer needed
5. **Error Handling**: Check for context existence before accessing
6. **Performance**: Minimize context switches in performance-critical code

## Advanced Features

### Nested Contexts
```lua
-- Create hierarchical contexts
InputLib.addContext("gameplay")
InputLib.addContext("gameplay.combat")
InputLib.addContext("gameplay.exploration")

-- Enable nested contexts
local gameplayContext = InputLib.getContext("gameplay")
local combatContext = InputLib.getContext("gameplay.combat")

gameplayContext.Enabled:SetCondition("active", true)
combatContext.Enabled:SetCondition("combatMode", true)
```

### Input Remapping
```lua
-- Dynamic input remapping
local function remapInput(contextName, actionName, newInput)
    local context = InputLib.getContext(contextName)
    if context and context.Actions[actionName] then
        context.Actions[actionName].InputType = newInput.InputType
        context.Actions[actionName].KeyCode = newInput.KeyCode
    end
end

-- Usage
remapInput("gameplay", "jump", {
    InputType = Enum.UserInputType.Keyboard,
    KeyCode = Enum.KeyCode.E
})
```

## Dependencies

- [`DataLib`](TLib/DataLib/init.luau): Used for Fold-based state management
- Standard Roblox APIs: `Enum.UserInputType`, `Enum.KeyCode`

## Performance Characteristics

- **Context Switching**: O(1) for enabling/disabling contexts
- **Action Lookup**: O(1) hash table lookup
- **Memory Usage**: Minimal overhead per context and action
- **Input Processing**: Fast event routing and handling

## Integration

InputLib integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for state-based input enabling
- Combine with [`TimeLib`](TLib/TimeLib/init.luau) for timed input sequences
- Pair with [`PromiseLib`](TLib/PromiseLib/init.luau) for async input handling