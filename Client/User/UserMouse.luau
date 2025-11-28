local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local UserMouse = {}

local function getCamera()
	return workspace.CurrentCamera
end

function UserMouse.getMouseCFrame()
	return Mouse.Hit
end

function UserMouse.getMouseTarget(filter : RaycastParams?)
	local result = UserMouse.Raycast(filter)

	return result and result.Instance
end

function UserMouse.Raycast(filter : RaycastParams?, maxRange : number?)
	local cam = getCamera()
	local mouseLocation = UserInputService:GetMouseLocation()
	local unitRay = cam:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
	local origin, normal = unitRay.Origin, unitRay.Direction
	local result = workspace:Raycast(origin, normal * (maxRange or 5000), filter)

	return result
end

function UserMouse.getMouseInfo()
	local hit = Mouse.Hit

	return hit.Position, hit.LookVector
end

return UserMouse
