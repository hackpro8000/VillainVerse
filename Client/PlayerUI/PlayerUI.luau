local CommonUtils = game.ReplicatedStorage.CommonUtils
local CommonPackages = game.ReplicatedStorage.Packages
local CommonResources = game.ReplicatedStorage.CommonResources
local LocalPlayer = game.Players.LocalPlayer

local RunService = game:GetService("RunService")

local ConstructibleClass = require(CommonUtils.ConstructibleClass)
local Promise = require(CommonPackages.Promise)

local ParentClass, PlayerUI = ConstructibleClass()

function PlayerUI:UIAwake()end

function PlayerUI:__instantiate()
	if not self.screenPrefab then
		return
	end
	
	local screenGui = self.screenPrefab:Clone()
	screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	
	self.screenGui = screenGui
end

function PlayerUI:RenderSteppedUpdate()end
function PlayerUI:HeartbeatUpdate()end

local function NewPlayerUI()
	local self = setmetatable({}, PlayerUI)
	
	function self.setScreenPrefabName(name)
		local screenPrefab = CommonResources.UIPrefabs.PlayerUIScreens:FindFirstChild(name)
		assert(screenPrefab, `Failed to set screen prefab. "{name}" is not a valid resource.`)
		
		self.screenPrefab = screenPrefab
	end
	
	function self.setName(name)
		self.name = name
	end
	
	RunService.RenderStepped:Connect(function(dt)
		self:RenderSteppedUpdate(dt)
	end)
	
	RunService.Heartbeat:Connect(function(dt)
		self:HeartbeatUpdate(dt)
	end)
	
	return self
end

return NewPlayerUI