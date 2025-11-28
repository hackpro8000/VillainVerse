local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Startup = require(ReplicatedStorage.Common.Startup)
local UserProfileManager = require(ServerScriptService.Server.User.UserProfileManager)
local TutorialSession = require(script.Parent.TutorialSession)

Startup.RegStart(function()
	UserProfileManager.OnProfileLoaded:Connect(function(player : Player, profile, replica)
		if profile.Data.should_take_tutorial == true then
			TutorialSession.startSession(player)
		end
	end)

	UserProfileManager.OnProfileOffloading:Connect(function(player : Player)
		local tutorialSessionID = TutorialSession.getSession()
		
		if tutorialSessionID then
			TutorialSession.endSession(tutorialSessionID)
		end
	end)
end)

return nil
