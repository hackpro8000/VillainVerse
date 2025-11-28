local ABILITY_LEVELS = {
	speed = 0,
	jump = 0,
	strength = 0,
	glide = 0,
}

local OWNED_BACKPACKS = {
	["SandwichBag"] = true
}

local ROOT = {
	playtime_today = 0,
	daily_login = 0,
	money_in_backpack = 0,
	money = 0,
	level = 1,
	exp = 0,
	rebirths = 0,
	lucky_spins = 0,
	free_lucky_spin_claimed_on = 0,
	revenges = 0,
	revives = 0,
	ability_points = 0,
	ability_levels = ABILITY_LEVELS,
	equipped_weapons = {},
	equipped_gadgets = {},
	equipped_backpack = "SandwichBag",
	owned_weapons = {},
	owned_gadgets = {},
	owned_backpacks = OWNED_BACKPACKS,
	has_claimed_group_rewards_today = false,
	has_taken_tutorial = false,
	should_take_tutorial = true,
	redeemed_codes = {},
	claimed_rewards_today = {},
	friends_referred_today = {},
}

return ROOT