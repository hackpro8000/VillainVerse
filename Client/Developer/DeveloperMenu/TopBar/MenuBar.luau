local Iris = require(game.ReplicatedStorage.CommonUtils.Iris)
local State = require(script.Parent.Parent.State)

local function WindowToggle(windowName, text)
	local windowEnabledState = State[`EnableWindow("{windowName}")`]
	
	if windowEnabledState then
		local item = Iris.MenuToggle {
			text or windowName
		}
		
		if item.checked() then
			windowEnabledState:set(true)
		elseif item.unchecked() then
			windowEnabledState:set(false)
		end
	end
end

return function()
	Iris.MenuBar()
		Iris.Menu{
			"Player"
		}
			WindowToggle("Player Stats")
		Iris.End()
	Iris.End()
end