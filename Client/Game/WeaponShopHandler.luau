--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local HUDUIHelper = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIHelper)
local HUD = require(ReplicatedStorage.Client.PlayerUI.Viewers.HUD)
local WeaponShopViewer = require(ReplicatedStorage.Client.PlayerUI.Viewers.WeaponShopViewer)
local Comm = require(ReplicatedStorage.Packages.Comm)
local BeamCircleEvents = require(ReplicatedStorage.Client.Game.BeamCircleSystem.BeamCircleEvents)
local BeamCircle = require(ReplicatedStorage.Client.Components.BeamCircle)

local WeaponShopHandlerComm = Comm.ClientComm.new(ReplicatedStorage.Common.Commspace, true, "WeaponShopHandler")
local WeaponShopHandler = setmetatable({}, {__index = WeaponShopHandlerComm:BuildObject()})
local _activeWeaponShop = nil

function onWeaponShopAdded(weaponShop)
	BeamCircleEvents.OnLocalPlayerEntered:Connect(function(beamCircleInstance)
		if beamCircleInstance == weaponShop.BeamCircle then
			HUDUIHelper.showStationButton("WeaponShop")
			_activeWeaponShop = weaponShop
		end
	end)

	BeamCircleEvents.OnLocalPlayerExited:Connect(function(beamCircleInstance)
		if beamCircleInstance == weaponShop.BeamCircle then
			HUDUIHelper.hideStationButton("WeaponShop")
			_activeWeaponShop = nil
			WeaponShopViewer:Unview()
		end
	end)
end

task.defer(function()
	HUD:OnStationButtonClicked("WeaponShop", function()
		WeaponShopViewer:ViewWeaponShop(_activeWeaponShop)
	end)

	HUDUIHelper.onStationButtonPressed("WeaponShop", function(isDown)
		if isDown then
			return
		end

		WeaponShopViewer:ViewWeaponShop(_activeWeaponShop)
		HUDUIHelper.hideStationButton("WeaponShop")
	end)
end)

for _, weaponShop in CollectionService:GetTagged("WeaponShop") do
	task.spawn(onWeaponShopAdded, weaponShop)
end
CollectionService:GetInstanceAddedSignal("WeaponShop"):Connect(onWeaponShopAdded)

return WeaponShopHandler
