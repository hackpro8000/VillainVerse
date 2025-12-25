# ModuleLib Documentation

## Overview
ModuleLib provides efficient module loading utilities for Roblox game development. It offers both serial and parallel loading strategies for ModuleScripts, automatic module detection, and dependency management.

## Core Components

### Module Loading System
The main module loading functionality for efficient script management.

**Location**: [`TLib/ModuleLib/init.luau`](TLib/ModuleLib/init.luau)

**Key Features**:
- Serial and parallel module loading strategies
- Automatic ModuleScript detection and collection
- Efficient loading based on dependency requirements
- Support for both children and descendant loading
- Type-safe loading operations

**API Reference**:

#### Types

**LoadType**
```lua
export type LoadType = "Serial" | "Parallel"
```
Defines the loading strategy for modules.

#### Functions

**LoadChildren(parent, loadType)**
- Loads ModuleScripts from direct children of a parent instance
- Parameters:
  - `parent`: Instance containing ModuleScripts as children
  - `loadType`: Loading strategy ("Serial" or "Parallel")
- Returns: Table of loaded modules
- Usage: `local modules = ModuleLib.LoadChildren(folder, "Serial")`

**LoadDescendants(ancestor, loadType)**
- Loads ModuleScripts from all descendants of an ancestor instance
- Parameters:
  - `ancestor`: Instance containing ModuleScripts in descendants
  - `loadType`: Loading strategy ("Serial" or "Parallel")
- Returns: Table of loaded modules
- Usage: `local modules = ModuleLib.LoadDescendants(game.ReplicatedStorage, "Parallel")`

## Implementation Details

### Module Collection
- Automatically detects ModuleScript instances in provided containers
- Filters out non-ModuleScript instances
- Maintains module name association for easy reference

### Loading Strategies

**Serial Loading**
- Loads modules one at a time in order
- Ensures dependency resolution
- Slower but safer for interdependent modules
- Use when modules have dependencies on each other

**Parallel Loading**
- Loads all modules simultaneously
- Faster execution
- Use when modules are independent
- Risk of dependency issues if modules depend on each other

### Memory Management
- Efficient module storage and retrieval
- Automatic cleanup of temporary loading data
- Minimal memory overhead during loading process

## Usage Examples

### Basic Module Loading
```lua
local ModuleLib = require(TLib.ModuleLib)

-- Load modules from a specific folder
local actionsFolder = game.ReplicatedStorage:WaitForChild("Actions")
local actionModules = ModuleLib.LoadChildren(actionsFolder, "Serial")

-- Access loaded modules
for moduleName, moduleScript in actionModules do
    print("Loaded:", moduleName)
    -- Use the module
    moduleScript.execute()
end
```

### Parallel Loading for Independent Modules
```lua
local ModuleLib = require(TLib.ModuleLib)

-- Load utility modules in parallel (faster)
local utilitiesFolder = game.ReplicatedStorage:WaitForChild("Utilities")
local utilityModules = ModuleLib.LoadChildren(utilitiesFolder, "Parallel")

-- All modules are loaded and ready to use
for moduleName, utility in utilityModules do
    print("Utility loaded:", moduleName)
end
```

### Descendant Loading for Complex Hierarchies
```lua
local ModuleLib = require(TLib.ModuleLib)

-- Load all modules from a complex folder structure
local gameModules = ModuleLib.LoadDescendants(game.ReplicatedStorage.GameModules, "Serial")

-- Access modules by their path
local playerModule = gameModules.PlayerSystem
local combatModule = gameModules.CombatSystem
local uiModule = gameModules.UI
```

### Dependency-Aware Loading
```lua
local ModuleLib = require(TLib.ModuleLib)

-- Load core modules first (serial)
local coreFolder = game.ReplicatedStorage.Core
local coreModules = ModuleLib.LoadChildren(coreFolder, "Serial")

-- Then load dependent modules (parallel, since core is already loaded)
local featureFolder = game.ReplicatedStorage.Features
local featureModules = ModuleLib.LoadChildren(featureFolder, "Parallel")
```

### Module Organization and Loading
```lua
-- Folder structure:
-- ReplicatedStorage/
--   Modules/
--     Core/
--       Data.lua
--       Events.lua
--     Systems/
--       Player/
--         Movement.lua
--         Combat.lua
--       UI/
--         HUD.lua
--         Menus.lua

local ModuleLib = require(TLib.ModuleLib)

-- Load core modules first (serial for dependency safety)
local coreModules = ModuleLib.LoadChildren(game.ReplicatedStorage.Modules.Core, "Serial")

-- Load system modules (can be parallel since core is loaded)
local systemModules = ModuleLib.LoadDescendants(game.ReplicatedStorage.Modules.Systems, "Parallel")

-- Use loaded modules
local dataManager = coreModules.Data
local eventManager = coreModules.Events
local playerMovement = systemModules.Player.Movement
local playerCombat = systemModules.Player.Combat
local hudManager = systemModules.UI.HUD
```

### Error Handling and Validation
```lua
local ModuleLib = require(TLib.ModuleLib)

-- Safe module loading with error handling
local function loadModulesSafely(folder, loadType)
    local success, result = pcall(function()
        return ModuleLib.LoadChildren(folder, loadType)
    end)
    
    if success then
        print("Successfully loaded", #result, "modules")
        return result
    else
        warn("Failed to load modules:", result)
        return {}
    end
end

-- Usage
local modules = loadModulesSafely(game.ReplicatedStorage.Modules, "Serial")
```

### Conditional Loading
```lua
local ModuleLib = require(TLib.ModuleLib)

-- Load modules based on game state or configuration
local function loadGameModules()
    local modules = {}
    
    -- Always load core modules
    modules.Core = ModuleLib.LoadChildren(game.ReplicatedStorage.Core, "Serial")
    
    -- Conditionally load optional modules
    if game:GetService("RunService").IsStudio then
        modules.Developer = ModuleLib.LoadChildren(game.ReplicatedStorage.DeveloperTools, "Parallel")
    end
    
    -- Load feature modules based on configuration
    local config = require(game.ReplicatedStorage.Config)
    if config.EnableCombat then
        modules.Combat = ModuleLib.LoadChildren(game.ReplicatedStorage.Combat, "Serial")
    end
    
    if config.EnableMultiplayer then
        modules.Networking = ModuleLib.LoadChildren(game.ReplicatedStorage.Networking, "Parallel")
    end
    
    return modules
end

local gameModules = loadGameModules()
```

## Best Practices

### Loading Strategy Selection

**Use Serial Loading When**:
- Modules have dependencies on each other
- Module execution order matters
- You need to ensure proper initialization sequence
- Loading core framework modules

**Use Parallel Loading When**:
- Modules are independent of each other
- You want maximum loading performance
- Module execution order doesn't matter
- Loading utility or helper modules

### Module Organization

**Folder Structure**:
```
ReplicatedStorage/
  Modules/
    Core/           # Framework modules (load serial)
      Data.lua
      Events.lua
      Utils.lua
    Systems/        # Game systems (load parallel after core)
      Player/
      Combat/
      UI/
    Features/       # Optional features (load conditionally)
      Multiplayer/
      Analytics/
```

**Naming Conventions**:
- Use descriptive module names
- Follow consistent naming patterns
- Avoid naming conflicts between modules

### Performance Optimization

**Batch Loading**:
```lua
-- Load related modules together
local function loadRelatedModules()
    -- Load all UI modules at once
    local uiModules = ModuleLib.LoadDescendants(game.ReplicatedStorage.UI, "Parallel")
    
    -- Load all system modules at once
    local systemModules = ModuleLib.LoadDescendants(game.ReplicatedStorage.Systems, "Parallel")
    
    return { UI = uiModules, Systems = systemModules }
end
```

**Lazy Loading**:
```lua
-- Load modules only when needed
local lazyModules = {}

function getModule(modulePath)
    if not lazyModules[modulePath] then
        local folder = game.ReplicatedStorage.Modules
        for part in modulePath:gmatch("[^%.]+") do
            folder = folder:WaitForChild(part)
        end
        lazyModules[modulePath] = require(folder)
    end
    return lazyModules[modulePath]
end

-- Usage
local playerModule = getModule("Systems.Player")
```

## Advanced Features

### Module Validation
```lua
local ModuleLib = require(TLib.ModuleLib)

-- Validate modules after loading
local function validateModules(modules)
    local validModules = {}
    
    for name, module in modules do
        if type(module) == "table" and module.init then
            validModules[name] = module
        else
            warn("Invalid module:", name)
        end
    end
    
    return validModules
end

local modules = ModuleLib.LoadChildren(folder, "Serial")
local validatedModules = validateModules(modules)
```

### Module Caching
```lua
-- Cache loaded modules to avoid reloading
local moduleCache = {}

local function getCachedModules(folder, loadType)
    local folderPath = folder:GetFullName()
    
    if not moduleCache[folderPath] then
        moduleCache[folderPath] = ModuleLib.LoadChildren(folder, loadType)
    end
    
    return moduleCache[folderPath]
end

-- Usage
local modules = getCachedModules(game.ReplicatedStorage.Modules, "Serial")
```

## Dependencies

- Standard Roblox APIs: `Instance:IsA()`, `Instance:GetChildren()`, `Instance:GetDescendants()`

## Performance Characteristics

- **Serial Loading**: O(n) where n is number of modules, ensures dependency resolution
- **Parallel Loading**: O(1) for start, O(n) for completion, faster but no dependency guarantees
- **Memory Usage**: Minimal overhead, stores module references
- **Collection Speed**: Fast ModuleScript detection and filtering

## Integration

ModuleLib integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for module-based data management
- Combine with [`CleanerLib`](TLib/CleanerLib/init.luau) for module lifecycle management
- Pair with [`NetLib`](TLib/NetLib/init.luau) for networked module loading