# DataLib
A comprehensive & comprehensible Data & State management library.

## Types
### StateContainer:
```luau
StateContainer<Actions = {[string] : Action}, Data = {}> : {
  Data : T,
} & Actions
```

### Action:
```luau
Action<F = () -> ()> : {
  listen : (listener : F) -> OrderedSignal<F>
  listenBefore : (listener : F) -> OrderedSignal<F>
}
```

### ServerAction:
```luau
middlewareFn : (player : Player) -> boolean

ServerAction<F = () -> ()> : Action & {
  withMiddleware : (middlewareFn : middlewareFn) -> {
    proceed : F
  }
}
```
### Fold
```luau
Fold : {
  Get(self : Fold) -> boolean,
  GetCondition(self : Fold, condition : string) -> boolean,
  SetCondition(self : Fold, condition : string, state : boolean) -> boolean
}
```

## Basic State Management
State management involves 2 different types of objects—StateContainers & Actions.



### Without Networking:
Defining a State Container is similar to defining an OOP table.
```lua
--/SomeStateContainer.luau

local Actions, Data = {}, {
  SomeTableOfStrings = {} :: {string},
  SomeNumber = 3 :: number
}

Actions.newString = DataLib.Action(function(str : string)
  table.insert(Data.SomeTableOfStrings, str)
end)

Actions.incrementNumber = DataLib.Action(function(amount : number)
  Data.SomeNumber += amount
end)

return DataLib.StateContainer(Actions, Data)
```
Operating on this state container would be as follows:
```lua
-- Import the state container
local SomeStateContainer = require("./SomeStateContainer")

-- Actions can be accessed and called directly like a function!
SomeStateContainer.newString("Hello, world!")
SomeStateContainer.incrementNumber(2)
```

### With Networking:
Adding network capabilities to a state container is as simple as 1, 2 without the 3!
```lua
-- ./SomeStateContainer.luau
-- KEEP IN MIND: State container *must* be accessible by both the server *and* client
local Actions, Data = {}, {
  SomeTableOfStrings = {} :: {string},
  SomeNumber = 3 :: number
}

Actions.newString = DataLib.Action(function(str : string)
  table.insert(Data.SomeTableOfStrings, str)
end)

Actions.incrementNumber = DataLib.Action(function(amount : number)
  Data.SomeNumber += amount
end)

return DataLib.StateContainer(Actions, Data)
:SetTag("NetworkDiscriminator", "SomeState")
:AddToNetwork()
```
Operating on this state container is similar to a non-networked state container:
```lua
-- *CAN ONLY BE DONE FROM THE SERVER*

-- Import the state container
local SomeStateContainer = require("./SomeStateContainer")

-- Actions are still accessible directly
SomeStateContainer.newString("Hello, world!")
SomeStateContainer.incrementNumber(2)

-- To replicate actions from the server to all clients, get the server interface and access the actions like you normally would on a non-networked state container.
SomeStateContainer:GetServer().newString("Hello, world! but from the server!")
SomeStateContainer:GetServer().incrementNumber(4)

-- To selectively replicate actions, define a middleware function:
local function middleware(player : Player)
  return player.Name == "Roblox" -- Return true to replicate to the player, false to ignore the player.
end

-- Instead of calling the action immediately, provide middleware by calling the action's withMiddleware(middleware) function and passing the middleware through before passing the arguments into the proceed function.
SomeStateContainer:GetServer().newString.withMiddleware(middleware).proceed("Hello world! But from the server to you specifically, Roblox!")
```

i dont feel like talking about data containers bruh