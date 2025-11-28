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

return PlayerStatusEffectsHandler
