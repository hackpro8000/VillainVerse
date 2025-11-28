local CommonUtils = game.ReplicatedStorage.CommonUtils

local StatusEffectHolder = require("../StatusEffectHolder")
local Matter = require(CommonUtils.Matter)

local function reduceStatusEffectDuration(world : Matter.World)
	local dt = Matter.useDeltaTime()
	
	for statusEffectEntityId, statusEffectInstances in world do
		for statusEffect, statusEffectInstance in statusEffectInstances do
			if statusEffect == StatusEffectHolder then
				continue
			end
			
			if statusEffectInstance.duration <= 0 then
				world:remove(statusEffectEntityId, statusEffect)
				
				continue
			end
			
			world:insert(statusEffectEntityId, statusEffectInstance:patch{
				duration = math.max(0, statusEffectInstance.duration - dt)
			})
		end
	end
end

return reduceStatusEffectDuration