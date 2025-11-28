return function(parent)
	local result = {}
	
	for _, moduleScript in parent:GetChildren() do
		table.insert(result, require(moduleScript))
	end
	
	return result
end