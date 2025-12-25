# TimeLib Documentation

## Overview
TimeLib provides time synchronization and management utilities for consistent timing across client and server in Roblox games. It offers a unified time system that maintains consistency regardless of client-server differences and provides tick-based timing for precise game logic.

## Core Components

### Time Synchronization System
TimeLib maintains synchronized time between server and client using workspace attributes.

**Location**: [`TLib/TimeLib/init.luau`](TLib/TimeLib/init.luau)

**Key Features**:
- Server-client time synchronization
- Tick-based timing system
- Automatic time correction and drift prevention
- Consistent timing across all game instances
- Type-safe time operations

**API Reference**:

#### Functions

**getTime()**
- Gets the current synchronized time
- Returns: Number representing current time in seconds
- Usage: `local currentTime = TimeLib.getTime()`

## Implementation Details

### Time Synchronization Mechanism
- Uses workspace attributes (`ServerTick` and `ClientTick`) for time storage
- Server increments time using RunService.Heartbeat
- Client synchronizes with server time and maintains local tick
- Automatic correction for time drift
- Consistent time base across all instances

### Server-Side Time Management
```lua
-- Server implementation
workspace:SetAttribute("ServerTick", 0)

RunService.Heartbeat:Connect(function(dt)
    workspace:SetAttribute("ServerTick", workspace:GetAttribute("ServerTick")+dt)
end)

function TimeLib.getTime()
    return workspace:GetAttribute("ServerTick")
end
```

### Client-Side Time Synchronization
```lua
-- Client implementation
workspace:SetAttribute("ClientTick", 0)

RunService.Heartbeat:Connect(function(dt)
    local tickDifference = workspace:GetAttribute("ServerTick") - workspace:GetAttribute("ClientTick")
    
    if tickDifference > 1 then
        -- Large time difference, sync immediately
        workspace:SetAttribute("ClientTick", workspace:GetAttribute("ServerTick"))
        return
    end
    
    -- Small difference, increment normally
    workspace:SetAttribute("ClientTick", workspace:GetAttribute("ClientTick")+dt)
end)

function TimeLib.getTime()
    return workspace:GetAttribute("ClientTick")
end
```

## Usage Examples

### Basic Time Usage
```lua
local TimeLib = require(TLib.TimeLib)

-- Get current game time
local currentTime = TimeLib.getTime()
print("Current time:", currentTime)

-- Use for timing operations
local startTime = TimeLib.getTime()

-- Perform some operation
wait(2)

local endTime = TimeLib.getTime()
local duration = endTime - startTime
print("Operation took:", duration, "seconds")
```

### Game Loop Timing
```lua
local TimeLib = require(TLib.TimeLib)

-- Fixed time step game loop
local lastTime = TimeLib.getTime()
local deltaTime = 0
local fixedStep = 1/60 -- 60 FPS

game:GetService("RunService").Heartbeat:Connect(function()
    local currentTime = TimeLib.getTime()
    deltaTime = currentTime - lastTime
    lastTime = currentTime
    
    -- Update game logic with fixed time step
    while deltaTime >= fixedStep do
        updateGameLogic(fixedStep)
        deltaTime -= fixedStep
    end
    
    -- Render with remaining time
    renderGame(deltaTime)
end)
```

### Cooldown Management
```lua
local TimeLib = require(TLib.TimeLib)

local cooldowns = {}

function startCooldown(playerId, cooldownTime)
    cooldowns[playerId] = TimeLib.getTime() + cooldownTime
end

function isOnCooldown(playerId)
    local cooldownEnd = cooldowns[playerId]
    if not cooldownEnd then
        return false
    end
    
    return TimeLib.getTime() < cooldownEnd
end

function getCooldownRemaining(playerId)
    local cooldownEnd = cooldowns[playerId]
    if not cooldownEnd then
        return 0
    end
    
    local remaining = cooldownEnd - TimeLib.getTime()
    return math.max(0, remaining)
end

-- Usage
startCooldown("player123", 5.0) -- 5 second cooldown

if isOnCooldown("player123") then
    print("Still cooling down, remaining:", getCooldownRemaining("player123"))
else
    print("Ready to use!")
end
```

### Timed Events
```lua
local TimeLib = require(TLib.TimeLib)

local timedEvents = {}

function scheduleEvent(delay, callback)
    local eventTime = TimeLib.getTime() + delay
    table.insert(timedEvents, {
        time = eventTime,
        callback = callback,
        active = true
    })
end

function processTimedEvents()
    local currentTime = TimeLib.getTime()
    
    for i = #timedEvents, 1, -1 do
        local event = timedEvents[i]
        
        if event.active and currentTime >= event.time then
            event.callback()
            event.active = false
            table.remove(timedEvents, i)
        end
    end
end

-- Setup event processing
game:GetService("RunService").Heartbeat:Connect(processTimedEvents)

-- Schedule events
scheduleEvent(3.0, function()
    print("3 seconds have passed!")
end)

scheduleEvent(5.0, function()
    print("5 seconds have passed!")
end)
```

### Performance Monitoring
```lua
local TimeLib = require(TLib.TimeLib)

local performanceMetrics = {}

function startPerformanceTimer(name)
    performanceMetrics[name] = {
        startTime = TimeLib.getTime(),
        endTime = nil,
        duration = nil
    }
end

function endPerformanceTimer(name)
    local metric = performanceMetrics[name]
    if metric then
        metric.endTime = TimeLib.getTime()
        metric.duration = metric.endTime - metric.startTime
        return metric.duration
    end
    return nil
end

function getPerformanceMetric(name)
    return performanceMetrics[name]
end

-- Usage
startPerformanceTimer("heavyCalculation")

-- Perform heavy calculation
for i = 1, 1000000 do
    math.random()
end

local duration = endPerformanceTimer("heavyCalculation")
print("Calculation took:", duration, "seconds")
```

### Animation Timing
```lua
local TimeLib = require(TLib.TimeLib)

function createAnimation(part, targetPosition, duration)
    local startTime = TimeLib.getTime()
    local startPosition = part.Position
    
    local connection = game:GetService("RunService").Heartbeat:Connect(function()
        local currentTime = TimeLib.getTime()
        local elapsed = currentTime - startTime
        
        if elapsed >= duration then
            part.Position = targetPosition
            connection:Disconnect()
            return
        end
        
        -- Linear interpolation
        local t = elapsed / duration
        part.Position = startPosition:Lerp(targetPosition, t)
    end)
    
    return connection
end

-- Usage
local part = workspace.Part
local animation = createAnimation(part, Vector3.new(10, 0, 10), 2.0)
```

### Game State Timing
```lua
local TimeLib = require(TLib.TimeLib)

local GameState = {
    MENU = 0,
    LOADING = 1,
    PLAYING = 2,
    PAUSED = 3,
    ENDED = 4
}

local currentGameState = GameState.MENU
local gameStateStartTime = TimeLib.getTime()

function setGameState(state)
    currentGameState = state
    gameStateStartTime = TimeLib.getTime()
end

function getGameStateDuration()
    return TimeLib.getTime() - gameStateStartTime
end

function isInState(state, minDuration)
    return currentGameState == state and getGameStateDuration() >= (minDuration or 0)
end

-- Usage
setGameState(GameState.PLAYING)

if isInState(GameState.PLAYING, 30.0) then
    print("Player has been playing for 30 seconds")
end
```

## Advanced Features

### Time Scaling
```lua
-- Implement time scaling for slow motion effects
local TimeLib = require(TLib.TimeLib)

local timeScale = 1.0
local lastScaledTime = TimeLib.getTime()

function getScaledTime()
    local currentTime = TimeLib.getTime()
    local deltaTime = currentTime - lastScaledTime
    lastScaledTime = currentTime
    
    return deltaTime * timeScale
end

function setTimeScale(scale)
    timeScale = math.clamp(scale, 0.1, 2.0)
end

-- Usage for slow motion
setTimeScale(0.5) -- 50% speed
```

### Precision Timing
```lua
-- High-precision timing for critical operations
local TimeLib = require(TLib.TimeLib)

function measurePrecisionTime(operation, iterations)
    local startTime = TimeLib.getTime()
    
    for i = 1, iterations do
        operation()
    end
    
    local endTime = TimeLib.getTime()
    local totalTime = endTime - startTime
    local averageTime = totalTime / iterations
    
    return {
        totalTime = totalTime,
        averageTime = averageTime,
        iterations = iterations
    }
end

-- Usage
local result = measurePrecisionTime(function()
    math.random()
end, 10000)

print("Total time:", result.totalTime)
print("Average time per operation:", result.averageTime)
```

### Time-Based Difficulty Scaling
```lua
local TimeLib = require(TLib.TimeLib)

function getDifficultyMultiplier()
    local gameTime = TimeLib.getTime()
    
    -- Increase difficulty over time
    local baseDifficulty = 1.0
    local timeMultiplier = gameTime * 0.01 -- Increase by 1% per 100 seconds
    
    return math.min(baseDifficulty + timeMultiplier, 5.0) -- Cap at 5x difficulty
end

-- Usage in game logic
local difficulty = getDifficultyMultiplier()
local enemyHealth = baseHealth * difficulty
local enemyDamage = baseDamage * difficulty
```

## Best Practices

### Time Usage Patterns
```lua
-- Always use TimeLib.getTime() instead of os.clock() or tick()
local startTime = TimeLib.getTime()

-- For frame-based timing, use deltaTime from Heartbeat
game:GetService("RunService").Heartbeat:Connect(function(deltaTime)
    -- Use deltaTime for frame-based calculations
    position += velocity * deltaTime
end)

-- For absolute timing, use TimeLib.getTime()
if TimeLib.getTime() - lastActionTime > cooldown then
    performAction()
end
```

### Performance Considerations
```lua
-- Cache time when used multiple times in same frame
local function updateGame()
    local currentTime = TimeLib.getTime()
    
    -- Use cached time for all calculations in this frame
    updatePhysics(currentTime)
    updateAI(currentTime)
    updateUI(currentTime)
end

game:GetService("RunService").Heartbeat:Connect(updateGame)
```

### Error Handling
```lua
-- Handle time-related errors gracefully
local function safeTimeOperation()
    local success, result = pcall(function()
        local time = TimeLib.getTime()
        return time * 2
    end)
    
    if not success then
        warn("Time operation failed:", result)
        return 0
    end
    
    return result
end
```

## Dependencies

- Standard Roblox APIs: `workspace`, `RunService`, `workspace:SetAttribute()`, `workspace:GetAttribute()`

## Performance Characteristics

- **Time Retrieval**: O(1) attribute access
- **Memory Usage**: Minimal overhead (2 workspace attributes)
- **Synchronization**: Automatic with minimal network overhead
- **Precision**: Frame-rate dependent but consistent

## Integration

TimeLib integrates seamlessly with other TLib modules:
- Use with [`PromiseLib`](TLib/PromiseLib/init.luau) for timed promises
- Combine with [`DataLib`](TLib/DataLib/init.luau) for time-based data operations
- Pair with [`OrderedSignal`](TLib/OrderedSignal/init.luau) for timed events