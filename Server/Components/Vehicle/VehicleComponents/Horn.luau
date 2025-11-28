local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)
local SoundManager = require(game.ReplicatedStorage.Common.World.SoundManager)
local RandomUtil = require(game.ReplicatedStorage.CommonUtils.RandomUtil)

local CommonResources = game.ReplicatedStorage.CommonResources
local Audio = CommonResources.Audio

local SoundFamilies = {
	["Car"] = {
		Audio.Horns.Car1,
		Audio.Horns.Car2,
	},
	
	["Truck"] = {
		Audio.Horns.Truck,
	}
}

local Horn = VehicleComponentBase(script.Name)

function Horn:Honk()
	local soundFamily = SoundFamilies[self.instance:GetAttribute("SoundFamily")]
	local soundPrefab = RandomUtil.RandomValue(soundFamily)
	
	SoundManager.playFromPrefab(soundPrefab, {
		Parent = self.vehicle:GetRoot()
	})
end

return Horn
