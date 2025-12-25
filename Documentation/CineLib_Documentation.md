# CineLib Documentation

## Overview
CineLib is an extensive camera management and cinematics library for creating cinematic sequences and camera effects in Roblox games. It provides professional-grade tools for camera control and cinematic production.

## Core Components

### CinematicController Class
The main controller class that manages cinematic sequences and camera modifications.

**Location**: [`TLib/CineLib/CinematicController.luau`](TLib/CineLib/CinematicController.luau)

**Key Features**:
- Camera modification system with ordered modifiers
- Render step integration for smooth camera updates
- Support for multiple camera properties (type, FOV, CFrame)
- Automatic cleanup and resource management
- Ordered modifier execution for predictable results

**API Reference**:

#### Constructor
```lua
local CinematicController = require(TLib.CineLib.CinematicController)
local cinematic = CinematicController.new(targetCamera)
```

#### Methods

**AddModifier(modifierInfo, modifier)**
- Adds a camera modifier to the controller
- Parameters:
  - `modifierInfo`: String formatted as "modifierID@order" (e.g., "shake@1", "zoom@2")
  - `modifier`: Function that operates on camera changes table
- Usage: `cinematic:AddModifier("shake@1", shakeFunction)`

**RemoveModifier(modifierID)**
- Removes a modifier by its ID
- Parameters:
  - `modifierID`: The ID part of the modifierInfo string
- Usage: `cinematic:RemoveModifier("shake")`

**Start(defaultCameraSettings)**
- Starts the cinematic controller
- Parameters:
  - `defaultCameraSettings`: Optional table with default camera properties
- Usage: `cinematic:Start({CameraType = Enum.CameraType.Scriptable, FOV = 70})`

**Destroy()**
- Stops the controller and cleans up resources
- Usage: `cinematic:Destroy()`

## Type Definitions

**Location**: [`TLib/CineLib/CineLibTypes.luau`](TLib/CineLib/CineLibTypes.luau)

### CameraChanges
```lua
export type CameraChanges = {
    CameraType : Enum.CameraType,
    FOV : number,
    CFrame : CFrame,
}
```
Represents the camera properties that can be modified.

### CameraModifier
```lua
export type CameraModifier = (cameraChanges : CameraChanges, dt : number) -> ()
```
Function type for camera modifiers that receive camera changes and delta time.

### CinematicController
```lua
export type CinematicController = setmetatable<{}, CinematicControllerMT> & {
    ID : string,
    TargetCamera : Camera,
}
```

## Usage Examples

### Basic Camera Control
```lua
local CinematicController = require(TLib.CineLib.CinematicController)
local camera = workspace.CurrentCamera
local cinematic = CinematicController.new(camera)

-- Define a camera modifier
local function lookAtPlayer(cameraChanges, dt)
    local player = game.Players.LocalPlayer
    if player.Character then
        cameraChanges.CFrame = CFrame.lookAt(cameraChanges.CFrame.Position, player.Character.Head.Position)
    end
end

-- Add the modifier
cinematic:AddModifier("followPlayer@1", lookAtPlayer)

-- Start the cinematic
cinematic:Start({
    CameraType = Enum.CameraType.Scriptable,
    FOV = 70,
    CFrame = CFrame.new(0, 10, 20)
})
```

### Cinematic Sequence
```lua
local cinematic = CinematicController.new(workspace.CurrentCamera)

-- Zoom effect modifier
local function zoomEffect(cameraChanges, dt)
    cameraChanges.FOV = 45 + math.sin(tick() * 2) * 10
end

-- Shake effect modifier
local function shakeEffect(cameraChanges, dt)
    local shake = Vector3.new(
        math.random(-1, 1) * 0.1,
        math.random(-1, 1) * 0.1,
        math.random(-1, 1) * 0.1
    )
    cameraChanges.CFrame = cameraChanges.CFrame * CFrame.fromVector3(shake)
end

-- Add modifiers with different priorities
cinematic:AddModifier("zoom@1", zoomEffect)
cinematic:AddModifier("shake@2", shakeEffect)

-- Start with cinematic settings
cinematic:Start({
    CameraType = Enum.CameraType.Scriptable,
    FOV = 60,
    CFrame = CFrame.new(0, 5, 10)
})
```

### Camera Transition System
```lua
local cinematic = CinematicController.new(workspace.CurrentCamera)

-- Smooth transition modifier
local function smoothTransition(cameraChanges, dt)
    local targetCFrame = CFrame.new(0, 10, 20)
    local currentCFrame = cameraChanges.CFrame or workspace.CurrentCamera.CFrame
    
    -- Lerp between current and target
    cameraChanges.CFrame = currentCFrame:Lerp(targetCFrame, dt * 2)
end

cinematic:AddModifier("transition@1", smoothTransition)
cinematic:Start()
```

## Implementation Details

### Modifier Execution Order
- Modifiers are executed in numerical order based on their "@order" value
- Lower numbers execute first (e.g., "@1" before "@2")
- Multiple modifiers can have the same order and will execute in registration order

### Camera Property Application
- Properties are applied in this order: CameraType → CFrame → FOV
- Each modifier can modify any or all properties
- Changes are cumulative across modifiers

### Render Step Integration
- Uses `Enum.RenderPriority.Camera.Value+1` for camera updates
- Runs after standard camera processing
- Provides smooth, frame-rate independent updates

### Resource Management
- Automatic cleanup of render step connections
- Unique ID generation for each controller instance
- Proper disposal of all resources on Destroy()

## Best Practices

1. **Modifier Order**: Use appropriate order values to control execution sequence
2. **Performance**: Keep modifier functions lightweight for smooth performance
3. **Cleanup**: Always call Destroy() when finished with a cinematic controller
4. **Camera Type**: Set CameraType to Scriptable for full control
5. **Delta Time**: Use dt parameter for frame-rate independent animations

## Advanced Features

### Dynamic Modifier Management
```lua
-- Add modifiers dynamically during gameplay
cinematic:AddModifier("explosionShake@3", explosionShakeFunction)

-- Remove modifiers when no longer needed
cinematic:RemoveModifier("explosionShake")

-- Replace modifiers
cinematic:RemoveModifier("oldModifier")
cinematic:AddModifier("newModifier@1", newModifierFunction)
```

### Multiple Camera Support
```lua
-- Create multiple cinematic controllers for different cameras
local mainCameraCinematic = CinematicController.new(workspace.MainCamera)
local cutsceneCameraCinematic = CinematicController.new(workspace.CutsceneCamera)

-- Control different cameras independently
mainCameraCinematic:AddModifier("follow@1", followPlayer)
cutsceneCameraCinematic:AddModifier("dolly@1", dollyZoom)
```

## Dependencies

- Standard Roblox APIs: `game:GetService("HttpService")`, `game:GetService("RunService")`
- [`OrderedSignal`](TLib/OrderedSignal/init.luau): Used internally for event management

## Performance Characteristics

- **Update Frequency**: Runs every render frame (~60 FPS)
- **Memory Usage**: Minimal per controller instance
- **CPU Usage**: Depends on modifier complexity
- **Thread Safety**: Safe for use in render step context

## Integration

CineLib integrates well with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for cinematic state management
- Combine with [`TimeLib`](TLib/TimeLib/init.luau) for timing-based effects
- Pair with [`PromiseLib`](TLib/PromiseLib/init.luau) for async cinematic sequences