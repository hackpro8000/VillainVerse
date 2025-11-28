--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local HUDUIHelper = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIHelper)
local HUD = require(ReplicatedStorage.Client.PlayerUI.Viewers.HUD)
local GadgetShopViewer = require(ReplicatedStorage.Client.PlayerUI.Viewers.GadgetShopViewer)
local Comm = require(ReplicatedStorage.Packages.Comm)
local BeamCircleEvents = require(ReplicatedStorage.Client.Game.BeamCircleSystem.BeamCircleEvents)
local BeamCircle = require(ReplicatedStorage.Client.Components.BeamCircle)

local GadgetShopHandlerComm = Comm.ClientComm.new(ReplicatedStorage.Common.Commspace, true, "GadgetShopHandler")
local GadgetShopHandler = setmetatable({}, {__index = GadgetShopHandlerComm:BuildObject()})
local _activeGadgetShop = nil

function onGadgetShopAdded(gadgetShop)
	BeamCircleEvents.OnLocalPlayerEntered:Connect(function(beamCircleInstance)
		if beamCircleInstance == gadgetShop.BeamCircle then
			HUDUIHelper.showStationButton("GadgetShop")
			_activeGadgetShop = gadgetShop
		end
	end)

	BeamCircleEvents.OnLocalPlayerExited:Connect(function(beamCircleInstance)
		if beamCircleInstance == gadgetShop.BeamCircle then
			HUDUIHelper.hideStationButton("GadgetShop")
			_activeGadgetShop = nil
		end
	end)
end

task.defer(function()
	HUD:OnStationButtonClicked("GadgetShop", function()
		GadgetShopViewer:ViewGadgetShop(_activeGadgetShop)
	end)
	
	HUDUIHelper.onStationButtonPressed("GadgetShop", function(isDown)
		if isDown then
			return
		end

		GadgetShopViewer:ViewGadgetShop(_activeGadgetShop)
		HUDUIHelper.hideStationButton("GadgetShop")
	end)
end)

for _, gadgetShop in CollectionService:GetTagged("GadgetShop") do
	task.spawn(onGadgetShopAdded, gadgetShop)
end
CollectionService:GetInstanceAddedSignal("GadgetShop"):Connect(onGadgetShopAdded)

return GadgetShopHandler
