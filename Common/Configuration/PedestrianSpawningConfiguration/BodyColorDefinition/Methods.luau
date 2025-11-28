local Methods = {}

function Methods:GetWeights()
	local result = {}
	
	for i, v in self do
		result[i] = v.Weight
	end
	
	return result
end

return Methods