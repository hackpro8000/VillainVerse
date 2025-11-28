--?module-ancestors {game.ReplicatedStorage}

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UILib = require(ReplicatedStorage.TLib.UILib)
local SoundManager = require(ReplicatedStorage.Common.World.SoundManager)

local function ButtonAnimated1(button : typeof(UILib.ButtonBasic()))
	local uiScale = Instance.new("UIScale", button.buttonInstance)
	local upper = button.buttonInstance.Upper
	local lower = button.buttonInstance.Lower
	
	local tweens = {}
	
	tweens[upper] = {}
	tweens[upper].PressedDown = TweenService:Create(
		upper, 
		TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{
			Position = lower.Position
		}
	)
	
	tweens[upper].PressedUp = TweenService:Create(
		upper, 
		TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{
			Position = UDim2.fromScale(0.5, 0.5)
		}
	)
	
	tweens[uiScale] = {}
	tweens[uiScale].Hovered = TweenService:Create(
		uiScale, 
		TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{
			Scale = 1.05
		}
	)
	tweens[uiScale].Unhovered = TweenService:Create(
		uiScale, 
		TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{
			Scale = 1
		}
	)

	button:ListenHover(function(isHovering)
		if isHovering then
			tweens[uiScale].Hovered:Play()
		else
			tweens[uiScale].Unhovered:Play()
		end
	end)
	
	button:ListenLMB(function(isDown)
		if isDown then
			tweens[upper].PressedDown:Play()
			SoundManager.playFromPrefab(ReplicatedStorage.CommonResources.Audio.UI.ButtonClick, {
				Parent = workspace
			})
		else
			tweens[upper].PressedUp:Play()
			task.wait(0.15)
		end
	end)
	
	return button
end

return ButtonAnimated1
