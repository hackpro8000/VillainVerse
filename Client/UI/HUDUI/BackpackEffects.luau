local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local UserProfileManager = require(ReplicatedStorage.Client.User.UserProfileManager)
local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)
local AllBackpacks = require(ReplicatedStorage.Common.Configuration.BackpackConfiguration.AllBackpacks)
local UILib = require(ReplicatedStorage.TLib.UILib)
local SoundManager = require(ReplicatedStorage.Common.World.SoundManager)

local LocalPlayer = Players.LocalPlayer

local CashParticleRegion = HUDUIViewer:FromRef("CashParticleRegion")

local function addCommas(number)
	local result = tostring(number)
		:reverse()
		:gsub("(%d%d%d)", "%1,")
		:reverse()
		:gsub("^,", "")

	return result
end

local function CreatePopInTween(cashParticle)
	local UIScale = Instance.new("UIScale", cashParticle)
	UIScale.Scale = 0
	
	return TweenService:Create(UIScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1
	})
end

local function CreateTravelTween(cashParticle)
	return TweenService:Create(cashParticle, TweenInfo.new(
			math.random(500,2000)/1000, 
			Enum.EasingStyle.Exponential, 
			Enum.EasingDirection.InOut
		),
		{
			ImageTransparency = 1,
			Position = UDim2.fromOffset(
				HUDUIViewer:FromRef("BackpackIcon").AbsolutePosition.X + HUDUIViewer:FromRef("BackpackIcon").AbsoluteSize.X/2,
				HUDUIViewer:FromRef("BackpackIcon").AbsolutePosition.Y + HUDUIViewer:FromRef("BackpackIcon").AbsoluteSize.Y
			)
		}
	)
end

local function RenderCashParticle()
	local cashParticle = HUDUIViewer:FromRef("CashLabel"):Clone()

	cashParticle.Position = UDim2.fromOffset(
		(math.random(-1000, 1000)/1000) * (CashParticleRegion.AbsoluteSize.X * 1.5) + CashParticleRegion.AbsolutePosition.X,
		(math.random(-1000, 1000)/1000) * (CashParticleRegion.AbsoluteSize.Y * 1.5) + CashParticleRegion.AbsolutePosition.Y
	)
	cashParticle.Size = UDim2.fromOffset(
		HUDUIViewer:FromRef("CashLabel").AbsoluteSize.X,
		HUDUIViewer:FromRef("CashLabel").AbsoluteSize.Y
	)

	cashParticle.Visible = true
	cashParticle.Parent = HUDUIViewer.Tree
	
	local popInTween = CreatePopInTween(cashParticle)
	local travelTween = CreateTravelTween(cashParticle)
	
	popInTween:Play()
	travelTween:Play()
	travelTween.Completed:Once(function()
		SoundManager.playFromPrefab(ReplicatedStorage.CommonResources.Audio.UI.Cash, {
			Pitch = math.random(700, 1000)/1000,
			Parent = workspace
		})
		
		cashParticle:Destroy()
	end)
	
	return cashParticle
end

local function ScatterCashParticles(count)
	for i = 1, count do
		RenderCashParticle()
	end
end

UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
	profile:ListenToWrite("FillBackpack", function(fillAmount)
		if fillAmount > 5000 then
			ScatterCashParticles(60)
		elseif fillAmount > 2500 then
			ScatterCashParticles(35)
		elseif fillAmount > 500 then
			ScatterCashParticles(25)
		elseif fillAmount < 250 then
			ScatterCashParticles(10)
		end
	end)
end)

return {}
