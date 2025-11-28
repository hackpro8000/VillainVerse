local CommonUtils = game.ReplicatedStorage.CommonUtils

local RunService = game:GetService("RunService")

local LoadChildrenNumbered = require(script.LoadChildrenNumbered)
local Matter = require(CommonUtils.Matter)
local World = require("./World")

local Loop = Matter.Loop.new(World)

Loop:scheduleSystems(LoadChildrenNumbered(script.Parent.StatusEffectSystems))
Loop:scheduleSystem(require("./Replication"))
Loop:begin{
	default = RunService.Heartbeat,
	Heartbeat = RunService.Heartbeat,
}

return Loop
