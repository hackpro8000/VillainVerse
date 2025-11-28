local MarketplaceProductConfiguration = {}

function MarketplaceProductConfiguration:GetProductFromId(productId)
	for productName, productConf in self do
		if productConf.ProductId == productId then
			return productName, productConf
		end
	end
end

return MarketplaceProductConfiguration
