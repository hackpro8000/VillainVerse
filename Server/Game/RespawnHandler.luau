local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local Server = game.ServerScriptService.Server

local Players = game:GetService("Players")

local Comm = require(CommonPackages.Comm)
local UserProfileManager = require(Server.User.UserProfileManager)
local WorldTick = require(Server.World.WorldTick)

local ActiveDeathTokens = {}
local RespawnHandler = {}
local RespawnHandlerComm = Comm.ServerComm.new(Common.Commspace, "RespawnHandler")

local CLIENT_OnDeathTokenCreated = RespawnHandlerComm:CreateSignal("OnDeathTokenCreated")
local CLIENT_OnDeathTokenExpired = RespawnHandlerComm:CreateSignal("OnDeathTokenExpired")

local function deepCopy(orig)
	local orig_type = type(orig)
	local copy
	if orig_type == 'table' then
		copy = {}
		for orig_key, orig_value in next, orig, nil do
			copy[deepCopy(orig_key)] = deepCopy(orig_value)
		end
		setmetatable(copy, deepCopy(getmetatable(orig)))
	else -- number, string, boolean, etc
		copy = orig
	end
	return copy
end

local function ClearBackpack(player)
	UserProfileManager.fetch(player):andThen(function(profile, profileReplica)
		profileReplica:SetValue("money_in_backpack", 0)
	end)
end

local function DeathToken(player)
	local profile, profileReplica = UserProfileManager.fetch(player):expect()
	local newDeathToken = {}
	
	newDeathToken.player = player
	newDeathToken.character = player.Character
	newDeathToken.deathCFrame = player.Character:GetPivot()
	newDeathToken.diedOn = WorldTick.get()
	newDeathToken.expiry = WorldTick.get() + Players.RespawnTime + 2
	newDeathToken.profileDataCopy = deepCopy(profile.Data)
	
	return newDeathToken
end

local function RespawnAsync(player)
	local deathToken = ActiveDeathTokens[player]
	
	if deathToken and WorldTick.get() < deathToken.expiry then
		ActiveDeathTokens[player] = nil
		CLIENT_OnDeathTokenExpired:FireFor({player})
		player:LoadCharacter()
	end
end

local function CanRevive(player)
	return true
end

local function ReviveAsync(player)
	if CanRevive(player) then
		local deathToken = ActiveDeathTokens[player]

		if deathToken and WorldTick.get() < deathToken.expiry then
			ActiveDeathTokens[player] = nil
			CLIENT_OnDeathTokenExpired:FireFor({player})
			player.CharacterAppearanceLoaded:Once(function(character)
				character:PivotTo(deathToken.deathCFrame)
			end)
			player:LoadCharacter()			
		end
	end
end

local function onPlayerAdded(player)
	local function onCharacterAdded(character)
		if ActiveDeathTokens[player] then
			ActiveDeathTokens[player] = nil
			CLIENT_OnDeathTokenExpired:FireFor({player})
		end
		
		local humanoid = character:WaitForChild("Humanoid")
		
		humanoid.Died:Once(function()
			ActiveDeathTokens[player] = DeathToken(player)
			ClearBackpack(player)
			
			CLIENT_OnDeathTokenCreated:FireFor({player}, ActiveDeathTokens[player])
			
			task.wait(Players.RespawnTime)
			
			if ActiveDeathTokens[player] then
				player:LoadCharacter()
			end
		end)
	end
	
	player:LoadCharacter()
	onCharacterAdded(player.Character or player.CharacterAdded:Wait())
	player.CharacterAdded:Connect(onCharacterAdded)
end

local function onPlayerRemoving(player)
	ActiveDeathTokens[player] = nil
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

RespawnHandlerComm:BindFunction("RespawnAsync", RespawnAsync)
RespawnHandlerComm:BindFunction("ReviveAsync", ReviveAsync)

return RespawnHandler
