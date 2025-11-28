return
{
	GetColorAtTime = function(self, groupId, timePosition)
		local group = self[groupId]
		local totalTime = group.GreenTime + group.YellowTime + group.RedTime
		local currentRelativeTime = (timePosition+group.Offset) % totalTime
		
		local isGreen = currentRelativeTime<group.GreenTime
		local isYellow = currentRelativeTime>group.GreenTime and 
			currentRelativeTime < group.GreenTime + group.YellowTime
		local isRed = (not isGreen) and (not isYellow)
		
		return isGreen and "Green" or 
			isYellow and "Yellow" or 
			isRed and "Red"
	end,
}