--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local UserProfileManager = require(ReplicatedStorage.Client.User.UserProfileManager)
local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)
local AllBackpacks = require(ReplicatedStorage.Common.Configuration.BackpackConfiguration.AllBackpacks)
local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local PlayerProfileHelper = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileHelper)

local LocalPlayer = Players.LocalPlayer

local function AddCommas(number)
	local result = tostring(number)
		:reverse()
		:gsub("(%d%d%d)", "%1,")
		:reverse()
		:gsub("^,", "")

	return result
end

local function UpdateMoneyInBackpack(moneyInBackpack)
	HUDUIViewer:SetLabel("TopCenter/BackpackContent", `${AddCommas(moneyInBackpack)}`)
end

local function UpdateBackpackCapacity(equippedBackpackSlot)
	local backpackConf = AllBackpacks[equippedBackpackSlot]

	HUDUIViewer:SetLabel("TopCenter/BackpackCapacity", `/${AddCommas(backpackConf.Capacity)}`)
end

UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
	UpdateMoneyInBackpack(profile.Data.money_in_backpack)
	profile:ListenToChange("money_in_backpack", UpdateMoneyInBackpack)

	UpdateBackpackCapacity(profile.Data.equipped_backpack)
	profile:ListenToChange("equipped_backpack", UpdateBackpackCapacity)
end)

PlayerProfileDataContainer:OnActionDone("ChangeShallowValue", function(userIDString : string, valueName : string, value : any)
	local profile = PlayerProfileHelper.getPlayerProfile(LocalPlayer)

	UpdateBackpackCapacity(profile.equipped_backpack)
	UpdateMoneyInBackpack(profile.money_in_backpack)
end)

return {}
