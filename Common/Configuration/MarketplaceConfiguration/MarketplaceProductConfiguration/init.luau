local MarketplaceGamepassConfiguration = 
	
{
	["Cash2500"] = {
		ProductId = 3260593838,
		ProductType = "CashPurchase",
		Meta = {
			Amount = 2500
		}
	},
	["Cash5000"] = {
		ProductId = 3260594026,
		ProductType = "CashPurchase",
		Meta = {
			Amount = 5000
		}
	},
	["Cash10000"] = {
		ProductId = 3260594200,
		ProductType = "CashPurchase",
		Meta = {
			Amount = 10000
		}
	},
	["Cash25000"] = {
		ProductId = 3260594407,
		ProductType = "CashPurchase",
		Meta = {
			Amount = 25000
		}
	},
	["Cash50000"] = {
		ProductId = 3260594685,
		ProductType = "CashPurchase",
		Meta = {
			Amount = 50000
		}
	},
	["Cash100000"] = {
		ProductId = 3260594928,
		ProductType = "CashPurchase",
		Meta = {
			Amount = 100000
		}
	},
	["LuckySpinX1"] = {
		ProductId = 3272904258,
		ProductType = "LuckySpin",
		Meta = {
			Amount = 1
		}
	},
	["Robux10"] = {
		ProductId = 3272707571,
		ProductType = "Donation",
		Meta = {}
	},
	["Robux50"] = {
		ProductId = 3272707573,
		ProductType = "Donation",
		Meta = {}
	},
	["Robux100"] = {
		ProductId = 3272707569,
		ProductType = "Donation",
		Meta = {}
	},
	["Robux500"] = {
		ProductId = 3272707568,
		ProductType = "Donation",
		Meta = {}
	},
	["Robux1000"] = {
		ProductId = 3272707567,
		ProductType = "Donation",
		Meta = {}
	},
	["Robux5000"] = {
		ProductId = 3272707570,
		ProductType = "Donation",
		Meta = {}
	},
	["Robux10000"] = {
		ProductId = 3272707572,
		ProductType = "Donation",
		Meta = {}
	},
	["Robux100000"] = {
		ProductId = 3272707565,
		ProductType = "Donation",
		Meta = {}
	},
}

return setmetatable(MarketplaceGamepassConfiguration, {
	__index = require(script.Methods)
})
