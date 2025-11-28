--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local HUDUIHelper = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIHelper)
local HUD = require(ReplicatedStorage.Client.PlayerUI.Viewers.HUD)
local Comm = require(ReplicatedStorage.Packages.Comm)
local BeamCircleEvents = require(ReplicatedStorage.Client.Game.BeamCircleSystem.BeamCircleEvents)
local BeamCircle = require(ReplicatedStorage.Client.Components.BeamCircle)
local BagShopViewer = require(ReplicatedStorage.Client.PlayerUI.Viewers.BagShopViewer)
local Startup = require(ReplicatedStorage.Common.Startup)

local BagShopHandlerComm = Comm.ClientComm.new(ReplicatedStorage.Common.Commspace, true, "BagShopHandler")
local BagShopHandler = setmetatable({}, {__index = BagShopHandlerComm:BuildObject()})
local _activeBagShop = nil

function onBagShopAdded(bagShop)
	BeamCircle.fetchFromInstance(bagShop.BeamCircle):andThen(function(beamCircle)
		beamCircle.onLocalPlayerEntered:Connect(function()
			HUD:ShowStationButton("BagShop")
			_activeBagShop = bagShop
		end)

		beamCircle.onLocalPlayerExit:Connect(function()
			HUD:ShowStationButton("")
			_activeBagShop = nil
			BagShopViewer:Unview()
		end)
	end)
	
	BeamCircleEvents.OnLocalPlayerEntered:Connect(function(beamCircleInstance)
		if beamCircleInstance == bagShop.BeamCircle then
			HUDUIHelper.showStationButton("BagShop")
			_activeBagShop = bagShop
		end
	end)
	
	BeamCircleEvents.OnLocalPlayerExited:Connect(function(beamCircleInstance)
		if beamCircleInstance == bagShop.BeamCircle then
			HUDUIHelper.hideStationButton("BagShop")
			_activeBagShop = nil
		end
	end)
end

Startup.RegStart(function()
	HUD:OnStationButtonClicked("BagShop", function()
		BagShopViewer:ViewBagShop(_activeBagShop)
	end)
	
	HUDUIHelper.onStationButtonPressed("BagShop", function(isDown)
		if isDown then
			return
		end
		
		BagShopViewer:ViewBagShop(_activeBagShop)
		HUDUIHelper.hideStationButton("BagShop")
	end)

	for _, bagShop in CollectionService:GetTagged("BagShop") do
		task.spawn(onBagShopAdded, bagShop)
	end
	CollectionService:GetInstanceAddedSignal("BagShop"):Connect(onBagShopAdded)
end)

return BagShopHandler
