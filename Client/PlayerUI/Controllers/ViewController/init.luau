local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BasicState = require(ReplicatedStorage.CommonUtils.BasicState)
local Loader = require(ReplicatedStorage.Packages.Loader)
local Rodux = require(ReplicatedStorage.CommonUtils.Rodux)

local Actions = Loader.LoadChildren(script.Actions)
local ViewState = BasicState.new(require(script))
local ViewController = {}

function ViewController.getState()
	return ViewState:getState()
end

return ViewController
