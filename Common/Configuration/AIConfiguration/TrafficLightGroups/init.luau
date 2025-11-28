return setmetatable({
	[1] = {
		Offset = 0,
		GreenTime = 40,
		YellowTime = 5,
		RedTime = 60,
	},
	
	[2] = {
		Offset = 30,
		GreenTime = 40,
		YellowTime = 5,
		RedTime = 60,
	}
}, {__index=require(script.Methods)})