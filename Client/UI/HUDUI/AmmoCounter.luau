--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponEvents = require(ReplicatedStorage.Client.Events.WeaponEvents)
local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)

local HUDUIAmmoCounter = {}

type AmmoUpdateEventArgs = {
	AmmoCurrent : number,
	AmmoMax : number,
}

HUDUIViewer:FromRef("BottomRight/AmmoCounter").Visible = false

WeaponEvents.ReloadStarted:Connect(function()
	HUDUIViewer:FromRef("BottomRight/AmmoCounter").Visible = true
	HUDUIViewer:SetLabel("BottomRight/AmmoCounter", "...")	
end)

WeaponEvents.AmmoUpdated:Connect(function(args : AmmoUpdateEventArgs)
	HUDUIViewer:FromRef("BottomRight/AmmoCounter").Visible = true
	HUDUIViewer:SetLabel("BottomRight/AmmoCounter", `{args.AmmoCurrent}/{args.AmmoMax}`)
end)

WeaponEvents.RangedWeaponUnequipped:Connect(function()
	HUDUIViewer:FromRef("BottomRight/AmmoCounter").Visible = false
end)

return HUDUIAmmoCounter
