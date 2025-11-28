local Server = game.ServerScriptService.Server

local exportComponents = require(script.exportComponents)

return exportComponents {
	Server.Game.PlayerStatusEffectsHandler.StatusEffectHolder;
	Server.Game.PlayerStatusEffectsHandler.StatusEffectTypes.ShockedDebuff;
}