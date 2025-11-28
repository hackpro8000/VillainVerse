--!nocheck
local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Common = game.ReplicatedStorage.Common
local Server = game.ServerScriptService.Server

local Players = game:GetService("Players")

local DonorDataHandler = require(Server.Game.DonorDataHandler)
local MarketplaceProductConfiguration = require(Common.Configuration.MarketplaceConfiguration.MarketplaceProductConfiguration)
local ReplicaComponent = require(CommonUtils.ReplicaComponent)

local DonorLeaderboard = ReplicaComponent {
	Tag = script.Name,
}

function DonorLeaderboard:Construct()
	self.gui = CommonResources.UIPrefabs.SurfaceUIs.DonorLeaderboard:Clone()
	self.gui.Parent = self.instance
	self.gui.Adornee = self.instance.SurfaceAdornee
	
	self:StartUpdating()
end

function DonorLeaderboard:StartUpdating()
	local template = self.gui.Root.TopDonorsList.DonorTemplate
	
	task.spawn(function()
		local entries = {}
		
		while true do			
			local list = DonorDataHandler.getLatestList()
			
			for i, entry in entries do
				entry:Destroy()
			end
			
			for rank, data in list:GetCurrentPage() do
				if data.value <= 0 then
					continue
				end

				local isOdd = rank % 2 == 1
				local color = isOdd and Color3.new(1,1,1) or Color3.new(0.784314, 0.784314, 0.784314)
				local entry = template:Clone()
				
				entry.Rank.Text = rank
				entry.Robux.Text = data.value
				entry.Username.Text = Players:GetNameFromUserIdAsync(data.key)
				entry.BackgroundColor3 = color
				entry.Visible = true
				entry.Parent = self.gui.Root.TopDonorsList
				
				table.insert(entries, entry)
			end
			
			task.wait(60)
		end
	end)
end

return DonorLeaderboard:Init()