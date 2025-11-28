local CommonPackages = game.ReplicatedStorage.Packages
local Server = game.ServerScriptService.Server

local RunService = game:GetService("RunService")

local Trove = require(CommonPackages.Trove)
local UserProfileManager = require(Server.User.UserProfileManager)

local PlaytimeTracker = {}
PlaytimeTracker.__index = PlaytimeTracker

function PlaytimeTracker.new(player)
	local self = setmetatable({}, PlaytimeTracker)
	
	self._cleanup = Trove.new()
	self._player = player
	self._currentSessionPlaytime = 0
	
	self:_fetchProfile()
	self:_initTracking()
	
	return self
end

function PlaytimeTracker:_perSecond(dt)
	self._currentSessionPlaytime += dt
	
	self._profileReplica:SetValue("playtime_today", self._profile.Data.playtime_today + dt)
end

function PlaytimeTracker:_fetchProfile()
	local profile, profileReplica = UserProfileManager.fetch(self._player):expect()
	
	self._profile = profile
	self._profileReplica = profileReplica
end

function PlaytimeTracker:_initTracking()
	self._cleanup:Add(task.spawn(function()
		while true do
			local dt = task.wait(1)
			self:_perSecond(dt)
		end
	end))
end

function PlaytimeTracker:Destroy()
	self._cleanup:Destroy()
end

return PlaytimeTracker
