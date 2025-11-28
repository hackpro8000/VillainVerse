local function ChangeButtonColor(buttonRig : typeof(script.ButtonType))
	local mutator = {}
	
	mutator.setUpperColor = function(color : Color3)
		buttonRig.Upper.BackgroundColor3 = color

		return mutator
	end
	
	mutator.setLowerColor = function(color : Color3)
		buttonRig.Lower.BackgroundColor3 = color

		return mutator
	end
	
	mutator.setBothColors = function(color : Color3)
		buttonRig.Upper.BackgroundColor3 = color
		buttonRig.Lower.BackgroundColor3 = color

		return mutator
	end
	
	return mutator
end

return ChangeButtonColor
