# UILib Documentation

## Overview
UILib provides user interface utilities and components for Roblox UI development. It offers a comprehensive system for creating interactive UI elements, managing UI viewers, and handling user interactions with type-safe operations.

## Core Components

### ButtonBasic Class
Basic button component with event handling and interaction support.

**Location**: [`TLib/UILib/buttonBasic.luau`](TLib/UILib/buttonBasic.luau)

**Key Features**:
- Mouse interaction event handling (click, hover)
- Ordered event system for predictable execution
- Trove-based resource management
- Type-safe button operations
- Automatic cleanup and disposal

**API Reference**:

#### Constructor
```lua
local UILib = require(TLib.UILib)
local button = UILib.ButtonBasic(guiButtonInstance)
```

#### Methods

**ListenHover(listenerFn, order)**
- Adds a hover event listener
- Parameters:
  - `listenerFn`: Function to execute on hover events
  - `order`: Optional execution order (number)
- Returns: Connection object
- Usage: `button:ListenHover(function(entering) print("Hover:", entering) end, 1)`

**ListenLMB(listenerFn, order)**
- Adds a left mouse button event listener
- Parameters:
  - `listenerFn`: Function to execute on mouse button events
  - `order`: Optional execution order (number)
- Returns: Connection object
- Usage: `button:ListenLMB(function(pressed) print("Click:", pressed) end, 1)`

**Destroy()**
- Destroys the button and cleans up resources
- Usage: `button:Destroy()`

### InteractionContext Class
Manages UI interactions and button discovery within a UI tree.

**Location**: [`TLib/UILib/interactionContext.luau`](TLib/UILib/interactionContext.luau)

**Key Features**:
- Automatic button discovery in UI trees
- Button ID-based access system
- Trove-based resource management
- Efficient interaction handling

**API Reference**:

#### Constructor
```lua
local InteractionContext = require(TLib.UILib.InteractionContext)
local context = InteractionContext.new(uiTreeInstance)
```

#### Methods

**GetButton(buttonID)**
- Gets a button by its ID
- Parameters:
  - `buttonID`: String identifier for the button
- Returns: ButtonBasic instance or nil
- Usage: `local button = context:GetButton("submitButton")`

**Destroy()**
- Destroys the context and cleans up resources
- Usage: `context:Destroy()`

### Viewer Class
Comprehensive UI viewer system for managing UI elements and interactions.

**Location**: [`TLib/UILib/viewer.luau`](TLib/UILib/viewer.luau)

**Key Features**:
- UI tree management and hydration
- Label and reference system for UI elements
- Visibility control and state management
- Automatic parent assignment
- Trove-based resource management

**API Reference**:

#### Constructor
```lua
local UILib = require(TLib.UILib)
local viewer = UILib.Viewer()
```

#### Methods

**Hydrate(tree)**
- Sets up the viewer with a UI tree
- Parameters:
  - `tree`: UI instance to manage
- Usage: `viewer:Hydrate(screenGui)`

**SetVisible(visible)**
- Sets the visibility of the UI tree
- Parameters:
  - `visible`: Boolean visibility state
- Usage: `viewer:SetVisible(true)`

**IsVisible()**
- Gets the current visibility state
- Returns: Boolean visibility state
- Usage: `local visible = viewer:IsVisible()`

**AutoParent()**
- Automatically parents the UI to the local player's PlayerGui
- Usage: `viewer:AutoParent()`

**SetParent(parent)**
- Sets a custom parent for the UI tree
- Parameters:
  - `parent`: Instance to parent the UI to
- Usage: `viewer:SetParent(workspace)`

**GetLabel(labelID)**
- Gets the content of a label
- Parameters:
  - `labelID`: String identifier for the label
- Returns: Label content (string or image)
- Usage: `local text = viewer:GetLabel("scoreLabel")`

**SetLabel(labelID, content)**
- Sets the content of a label
- Parameters:
  - `labelID`: String identifier for the label
  - `content`: New content (string for TextLabel/TextBox, string for ImageLabel)
- Usage: `viewer:SetLabel("scoreLabel", "Score: 100")`

**SetLabelVisible(labelID, visible)**
- Sets the visibility of a specific label
- Parameters:
  - `labelID`: String identifier for the label
  - `visible`: Boolean visibility state
- Usage: `viewer:SetLabelVisible("scoreLabel", true)`

**IsLabelVisible(labelID)**
- Checks if a label is visible
- Parameters:
  - `labelID`: String identifier for the label
- Returns: Boolean visibility state
- Usage: `local visible = viewer:IsLabelVisible("scoreLabel")`

**GetLabelInstance(labelID)**
- Gets the actual UI instance of a label
- Parameters:
  - `labelID`: String identifier for the label
- Returns: UI instance or nil
- Usage: `local label = viewer:GetLabelInstance("scoreLabel")`

**FromRef(refID)**
- Gets a UI element by its reference ID
- Parameters:
  - `refID`: String identifier for the reference
- Returns: UI instance or nil
- Usage: `local frame = viewer:FromRef("mainFrame")`

**ChildrenFromRef(refID)**
- Gets children of a referenced UI element
- Parameters:
  - `refID`: String identifier for the reference
- Returns: Array of child instances
- Usage: `local children = viewer:ChildrenFromRef("container")`

**DescendantsFromRef(refID)**
- Gets descendants of a referenced UI element
- Parameters:
  - `refID`: String identifier for the reference
- Returns: Array of descendant instances
- Usage: `local descendants = viewer:DescendantsFromRef("container")`

**AddToCleanup(...)**
- Adds resources to the viewer's cleanup list
- Parameters: Resources to clean up
- Returns: Added resources
- Usage: `viewer:AddToCleanup(connection, instance)`

**Destroy()**
- Destroys the viewer and cleans up all resources
- Usage: `viewer:Destroy()`

## Usage Examples

### Basic Button System
```lua
local UILib = require(TLib.UILib)

-- Create buttons from UI
local submitButton = UILib.ButtonBasic(workspace.UI.SubmitButton)
local cancelButton = UILib.ButtonBasic(workspace.UI.CancelButton)

-- Set up button interactions
submitButton:ListenHover(function(entering)
    if entering then
        submitButton.ButtonInstance.BackgroundColor3 = Color3.new(0.8, 0.8, 1.0)
    else
        submitButton.ButtonInstance.BackgroundColor3 = Color3.new(0.5, 0.5, 1.0)
    end
end)

submitButton:ListenLMB(function(pressed)
    if pressed then
        print("Submit button pressed")
        handleSubmit()
    end
end)

cancelButton:ListenLMB(function(pressed)
    if pressed then
        print("Cancel button pressed")
        cancelAction()
    end
end)
```

### Interaction Context Management
```lua
local InteractionContext = require(TLib.UILib.InteractionContext)

-- Create interaction context for a UI panel
local panelContext = InteractionContext.new(workspace.UI.Panel)

-- Get buttons by ID
local startButton = panelContext:GetButton("startButton")
local pauseButton = panelContext:GetButton("pauseButton")
local resumeButton = panelContext:GetButton("resumeButton")

-- Set up button behaviors
if startButton then
    startButton:ListenLMB(function(pressed)
        if pressed then
            startGame()
        end
    end)
end

if pauseButton then
    pauseButton:ListenLMB(function(pressed)
        if pressed then
            pauseGame()
        end
    end)
end
```

### Comprehensive UI Viewer
```lua
local UILib = require(TLib.UILib)

-- Create and setup viewer
local gameUI = UILib.Viewer()
gameUI:Hydrate(workspace.UI.GameHUD)

-- Set up UI elements
gameUI:SetLabel("scoreLabel", "Score: 0")
gameUI:SetLabel("healthLabel", "Health: 100%")
gameUI:SetLabelVisible("debugLabel", false) -- Hide debug info

-- Get UI elements for manipulation
local scoreLabel = gameUI:GetLabelInstance("scoreLabel")
local healthBar = gameUI:FromRef("healthBar")
local inventoryGrid = gameUI:ChildrenFromRef("inventoryContainer")

-- Update UI dynamically
function updateScore(newScore)
    gameUI:SetLabel("scoreLabel", "Score: " .. newScore)
end

function updateHealth(healthPercent)
    gameUI:SetLabel("healthLabel", "Health: " .. healthPercent .. "%")
    
    -- Update health bar visual
    local healthFill = gameUI:FromRef("healthFill")
    if healthFill then
        healthFill.Size = UDim2.new(healthPercent / 100, 0, 1, 0)
    end
end

-- Handle UI interactions
local inventoryButton = gameUI:GetLabelInstance("inventoryButton")
if inventoryButton then
    local buttonHandler = UILib.ButtonBasic(inventoryButton)
    buttonHandler:ListenLMB(function(pressed)
        if pressed then
            toggleInventory()
        end
    end)
end
```

### Dynamic UI Management
```lua
local UILib = require(TLib.UILib)

-- Create multiple viewers for different UI states
local mainMenu = UILib.Viewer()
mainMenu:Hydrate(workspace.UI.MainMenu)
mainMenu:SetVisible(true)

local inGameHUD = UILib.Viewer()
inGameHUD:Hydrate(workspace.UI.InGameHUD)
inGameHUD:SetVisible(false)

local pauseMenu = UILib.Viewer()
pauseMenu:Hydrate(workspace.UI.PauseMenu)
pauseMenu:SetVisible(false)

-- UI state management
function setGameState(state)
    -- Hide all UI
    mainMenu:SetVisible(false)
    inGameHUD:SetVisible(false)
    pauseMenu:SetVisible(false)
    
    -- Show appropriate UI
    if state == "mainMenu" then
        mainMenu:SetVisible(true)
    elseif state == "inGame" then
        inGameHUD:SetVisible(true)
    elseif state == "paused" then
        pauseMenu:SetVisible(true)
    end
end

-- Setup UI interactions
local playButton = mainMenu:GetLabelInstance("playButton")
if playButton then
    local button = UILib.ButtonBasic(playButton)
    button:ListenLMB(function(pressed)
        if pressed then
            setGameState("inGame")
        end
    end)
end

local pauseButton = inGameHUD:GetLabelInstance("pauseButton")
if pauseButton then
    local button = UILib.ButtonBasic(pauseButton)
    button:ListenLMB(function(pressed)
        if pressed then
            setGameState("paused")
        end
    end)
end
```

### Advanced UI Component System
```lua
local UILib = require(TLib.UILib)

-- Create reusable UI components
local function createButtonComponent(config)
    local component = {
        viewer = UILib.Viewer(),
        config = config
    }
    
    -- Hydrate with template
    component.viewer:Hydrate(config.template)
    
    -- Setup label
    if config.label then
        component.viewer:SetLabel("label", config.label)
    end
    
    -- Setup click handler
    if config.onClick then
        local buttonInstance = component.viewer:GetLabelInstance("button")
        if buttonInstance then
            local button = UILib.ButtonBasic(buttonInstance)
            button:ListenLMB(function(pressed)
                if pressed then
                    config.onClick()
                end
            end)
        end
    end
    
    -- Setup hover effects
    local buttonInstance = component.viewer:GetLabelInstance("button")
    if buttonInstance then
        local button = UILib.ButtonBasic(buttonInstance)
        button:ListenHover(function(entering)
            local background = component.viewer:FromRef("background")
            if background then
                background.BackgroundColor3 = entering and 
                    Color3.new(0.9, 0.9, 1.0) or 
                    Color3.new(0.7, 0.7, 0.9)
            end
        end)
    end
    
    return component
end

-- Create multiple buttons
local buttons = {}
table.insert(buttons, createButtonComponent({
    template = workspace.UI.ButtonTemplate,
    label = "Start Game",
    onClick = function() startGame() end
}))

table.insert(buttons, createButtonComponent({
    template = workspace.UI.ButtonTemplate,
    label = "Settings",
    onClick = function() showSettings() end
}))

table.insert(buttons, createButtonComponent({
    template = workspace.UI.ButtonTemplate,
    label = "Quit",
    onClick = function() quitGame() end
}))

-- Position buttons
for i, button in ipairs(buttons) do
    local frame = button.viewer:FromRef("frame")
    if frame then
        frame.Position = UDim2.new(0, 0, 0, (i - 1) * 60)
    end
end
```

### UI Animation and Effects
```lua
local UILib = require(TLib.UILib)
local TweenService = game:GetService("TweenService")

-- Create animated UI element
local animatedUI = UILib.Viewer()
animatedUI:Hydrate(workspace.UI.AnimatedPanel)

-- Animation functions
function fadeInUI(duration)
    local panel = animatedUI:FromRef("panel")
    if panel then
        local tween = TweenService:Create(panel, TweenInfo.new(duration), {
            BackgroundTransparency = 0
        })
        tween:Play()
    end
end

function slideInUI(duration)
    local panel = animatedUI:FromRef("panel")
    if panel then
        panel.Position = UDim2.new(-1, 0, 0.5, -100) -- Off-screen left
        
        local tween = TweenService:Create(panel, TweenInfo.new(duration), {
            Position = UDim2.new(0, 50, 0.5, -100)
        })
        tween:Play()
    end
end

function pulseButton(buttonID, duration)
    local button = animatedUI:FromRef(buttonID)
    if button then
        local originalSize = button.Size
        
        local tween1 = TweenService:Create(button, TweenInfo.new(duration/2), {
            Size = originalSize + UDim2.new(0, 10, 0, 10)
        })
        
        local tween2 = TweenService:Create(button, TweenInfo.new(duration/2), {
            Size = originalSize
        })
        
        tween1.Completed:Connect(function()
            tween2:Play()
        end)
        
        tween1:Play()
    end
end

-- Usage
fadeInUI(1.0)
slideInUI(0.5)

-- Pulse effect on hover
local interactiveButton = animatedUI:FromRef("interactiveButton")
if interactiveButton then
    local button = UILib.ButtonBasic(interactiveButton)
    button:ListenHover(function(entering)
        if entering then
            pulseButton("interactiveButton", 0.5)
        end
    end)
end
```

## Implementation Details

### Resource Management
- Uses Trove for automatic resource cleanup
- Proper disposal of event connections
- Memory-efficient UI element tracking
- Automatic cleanup on viewer destruction

### Performance Optimization
- Efficient UI tree traversal
- Minimal overhead for interaction handling
- Optimized label and reference lookups
- Smart visibility management

### Error Handling
- Graceful handling of missing UI elements
- Safe access to UI properties
- Proper cleanup on errors
- Type-safe operations

## Best Practices

### UI Organization
```lua
-- Use consistent naming conventions
local UIElements = {
    BUTTONS = {
        START = "startButton",
        PAUSE = "pauseButton",
        RESUME = "resumeButton"
    },
    LABELS = {
        SCORE = "scoreLabel",
        HEALTH = "healthLabel",
        TIME = "timeLabel"
    },
    REFS = {
        PANEL = "mainPanel",
        CONTAINER = "uiContainer",
        BACKGROUND = "background"
    }
}

-- Access elements consistently
local scoreLabel = viewer:GetLabel(UIElements.LABELS.SCORE)
local startButton = viewer:GetLabelInstance(UIElements.BUTTONS.START)
local mainPanel = viewer:FromRef(UIElements.REFS.PANEL)
```

### Event Management
```lua
-- Always clean up events
local function setupUIEvents(viewer)
    local cleanup = {}
    
    -- Setup events
    local startButton = viewer:GetLabelInstance("startButton")
    if startButton then
        local button = UILib.ButtonBasic(startButton)
        table.insert(cleanup, button:ListenLMB(function(pressed)
            if pressed then
                startGame()
            end
        end))
    end
    
    -- Return cleanup function
    return function()
        for _, connection in cleanup do
            connection:Disconnect()
        end
    end
end

-- Usage
local cleanupEvents = setupUIEvents(viewer)
-- Later...
cleanupEvents()
```

### UI State Management
```lua
-- Manage UI states consistently
local UIState = {
    MAIN_MENU = "mainMenu",
    IN_GAME = "inGame",
    PAUSED = "paused",
    LOADING = "loading"
}

local currentUIState = UIState.MAIN_MENU

function switchUIState(newState)
    -- Hide current state
    if currentUIState == UIState.MAIN_MENU then
        mainMenu:SetVisible(false)
    elseif currentUIState == UIState.IN_GAME then
        inGameHUD:SetVisible(false)
    elseif currentUIState == UIState.PAUSED then
        pauseMenu:SetVisible(false)
    end
    
    -- Show new state
    if newState == UIState.MAIN_MENU then
        mainMenu:SetVisible(true)
    elseif newState == UIState.IN_GAME then
        inGameHUD:SetVisible(true)
    elseif newState == UIState.PAUSED then
        pauseMenu:SetVisible(true)
    end
    
    currentUIState = newState
end
```

## Dependencies

- [`Trove`](https://github.com/Kampfkarren/trove): Used for resource management
- Standard Roblox APIs: `TweenService`, `UDim2`, `Color3`

## Performance Characteristics

- **UI Element Access**: O(1) for label and reference lookups
- **Event Handling**: O(1) for event firing
- **Memory Usage**: Minimal overhead per UI element
- **Cleanup**: Efficient resource disposal

## Integration

UILib integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for UI data binding
- Combine with [`TimeLib`](TLib/TimeLib/init.luau) for timed UI updates
- Pair with [`OrderedSignal`](TLib/OrderedSignal/init.luau) for UI event management