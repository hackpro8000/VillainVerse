local OrderedSignal = require(game:GetService("ReplicatedStorage").TLib.OrderedSignal)

return {
	ReloadStarted = OrderedSignal.new(),
	ReloadEnded = OrderedSignal.new(),
	AmmoUpdated = OrderedSignal.new(),
	RangedWeaponEquipped = OrderedSignal.new(),
	RangedWeaponUnequipped = OrderedSignal.new(),
}