local BaseProduct = {}
BaseProduct.__index = BaseProduct

function BaseProduct:OnPurchase()
	warn(debug.traceback("BaseProduct:OnPurchase() was not defined!"))
	
	return false
end

return function()
	return setmetatable({}, BaseProduct)
end
