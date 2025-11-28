local CommonUtils = game.ReplicatedStorage.CommonUtils

local Players = game:GetService("Players")

local StatusEffectHolder = require(script.StatusEffectHolder)
local Loop = require(script.Loop)
local Matter = require(CommonUtils.Matter)
local World = require(script.World)

local PlayerStatusEffectsHandler = {}
PlayerStatusEffectsHandler.StatusEffectTypes = script.StatusEffectTypes

function PlayerStatusEffectsHandler.getStatusEffectInstance(player, statusEffect)
	local statusEffectEntityId = PlayerStatusEffectsHandler.getStatusEffectEntityId(player)

	return statusEffectEntityId and World:get(statusEffectEntityId, statusEffect) or nil
end

function PlayerStatusEffectsHandler.getStatusEffectEntityId(player)
	for statusEffectEntityId, statusEffectHolder in World:query(StatusEffectHolder) do
		if statusEffectHolder.player == player then
			return statusEffectEntityId
		end
	end
end

function PlayerStatusEffectsHandler.addStatusEffect(player, statusEffect, duration, data)
	local statusEffectEntityId = PlayerStatusEffectsHandler.getStatusEffectEntityId(player)
	
	if World:contains(statusEffectEntityId) then
		local data = data or {}
		data.duration = duration
		local statusEffectInstance = World:get(statusEffectEntityId, statusEffect)
		
		if statusEffectInstance then
			World:insert(statusEffectEntityId, statusEffectInstance:patch(data))
		else
			World:insert(statusEffectEntityId, statusEffect(data))
		end
	end
end

local function onPlayerAdded(player)
	World:spawn(StatusEffectHolder {
		player = player
	})
end

local function onPlayerRemoved(player)
	local statusEffectEntityId = PlayerStatusEffectsHandler.getStatusEffectEntityId(player)

	if statusEffectEntityId then
		World:despawn(statusEffectEntityId)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoved)

return PlayerStatusEffectsHandler
