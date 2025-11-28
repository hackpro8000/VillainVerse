local Iris = require(game.ReplicatedStorage.CommonUtils.Iris)
local DeveloperMenuCommandPackets = require(game.ReplicatedStorage.Common.Packets.DeveloperMenuCommandPackets)

return function(player, playerProfile, statName)
	Iris.SameLine()
	Iris.Text{
		statName
	}
	local inputNum = Iris.InputNum{
		""
	}

	if inputNum.numberChanged() then
		DeveloperMenuCommandPackets.packets.editProfileValue.send {
			path = `ability_levels.{statName}`,
			newValue = inputNum.state.number:get(),
			target = player,
		}
	end

	inputNum.state.number:set(playerProfile.Data.ability_levels[statName])
	Iris.End()

	return inputNum
end