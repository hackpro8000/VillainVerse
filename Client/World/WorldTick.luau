local RunService = game:GetService("RunService")

local WorldTick = {}

local ServerTickValue = workspace:WaitForChild("ServerTick")
local ClientTickValue = Instance.new("NumberValue", workspace)
ClientTickValue.Name = "ClientTick"

RunService.Heartbeat:Connect(function(dt)
	ClientTickValue.Value += dt
	
	if ServerTickValue.Value - ClientTickValue.Value > 1 then
		ClientTickValue.Value = ServerTickValue.Value
	end
end)

function WorldTick.get()
	return ClientTickValue.Value
end

return WorldTick
