return {
	Weight = 1,
	Writes = {
		-- nothing yet, give the player their spin back.
		{"IncrementLuckySpins", 1}
	},
	DisplayData = require(script.displayData)
}