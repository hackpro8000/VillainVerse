local RunService = game:GetService("RunService")

local WorldTick = {}

local ServerTickValue = Instance.new("NumberValue", workspace)
ServerTickValue.Name = "ServerTick"

RunService.Heartbeat:Connect(function(dt)
	ServerTickValue.Value += dt
end)

function WorldTick.get()
	return ServerTickValue.Value
end

return WorldTick
