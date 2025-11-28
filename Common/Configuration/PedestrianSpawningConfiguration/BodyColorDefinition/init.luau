local Body, Methods = {

	{
		Color = Color3.fromRGB(188, 155, 93),
		Weight = 50
	},

	{
		Color = Color3.fromRGB(204, 142, 105),
		Weight = 20
	},

	{
		Color = Color3.fromRGB(126, 104, 63),
		Weight = 20
	},

	{
		Color = Color3.fromRGB(108, 88, 75),
		Weight = 10,
	},

}, require(script.Methods)

return setmetatable(Body, {__index = Methods})