local Common = game.ReplicatedStorage.Common

local AllBackpacks = require(Common.Configuration.BackpackConfiguration.AllBackpacks)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local UserProfileDefault = require(Common.User.UserProfileDefault)

local UserProfile = {}

function getRequiredExp(currentLevel : number, rebirths : number)
	return math.max(1, rebirths * PlayerProgressionConfiguration.expMultPerRebirth) * PlayerProgressionConfiguration.expMultPerRebirth * (currentLevel >= 2 and currentLevel < 1000
		and math.round(PlayerProgressionConfiguration.expHeight / (1 + math.exp(1) ^ (-PlayerProgressionConfiguration.expSteepness * (currentLevel - PlayerProgressionConfiguration.expMidpointX))) + 100)
		or currentLevel < 2 and 100
		or math.huge)
end

function CanLevelUp(self)
	local data = self.Data
	local requiredExp = getRequiredExp(data.level, data.rebirths)

	return data.exp >= requiredExp and data.level < 100
end

function LevelUp(self)
	local data = self.Data
	local requiredExp = getRequiredExp(data.level, data.rebirths)

	self:Write("IncrementLevel", 1)
	self:SetValue({"exp"}, data.exp - requiredExp)

	if CanLevelUp(self) then
		LevelUp(self)
	end
end

function UserProfile:FillBackpack(amount, metadata)
	local data = self.Data
	local backpackConf = AllBackpacks[data.equipped_backpack]
	
	self:SetValue({"money_in_backpack"}, math.clamp(data.money_in_backpack + amount, 0, backpackConf.Capacity))
end

function UserProfile:EquipBackpack(backpackType, metadata, forced)
	local data = self.Data
	
	if forced or data.owned_backpacks[backpackType] then
		self:SetValue({"equipped_backpack"}, backpackType)
	end
end

function UserProfile:EquipGadget(gadgetType, metadata, forced)
	local data = self.Data

	if gadgetType and (forced or data.owned_gadgets[gadgetType]) then
		self:SetValue({"equipped_gadgets", gadgetType}, true)
	end
end

function UserProfile:EquipWeapon(weaponType, metadata, forced)
	local data = self.Data

	if weaponType and (forced or data.owned_weapons[weaponType]) then
		self:SetValue({"equipped_weapons", weaponType}, true)
	end
end

function UserProfile:SellMoneyInBackpack()
	local data = self.Data
	local moneyInBackpack = data.money_in_backpack
	
	self:SetValue({"money_in_backpack"}, 0)
	self:SetValue({"money"}, data.money + moneyInBackpack)
end

function UserProfile:ClearBackpack(metadata)
	local data = self.Data
	self:SetValue({"money_in_backpack"}, 0)
end

function UserProfile:IncrementMoney(amount, metadata)
	local data = self.Data
	
	self:SetValue({"money"}, data.money + amount)
end

function UserProfile:IncrementLuckySpins(amount)
	local data = self.Data
	self:SetValue({"lucky_spins"}, data.lucky_spins + amount)
end

function UserProfile:IncrementRevenges(amount)
	local data = self.Data
	self:SetValue({"revenges"}, data.revenges + amount)
end

function UserProfile:IncrementRevives(amount)
	local data = self.Data
	self:SetValue({"revives"}, data.revives + amount)
end

function UserProfile:IncrementRebirths(amount, metadata)
	local data = self.Data
	self:SetValue({"rebirths"}, data.rebirths + amount)
end

function UserProfile:Rebirth()
	local data = self.Data
	local requiredExp = getRequiredExp(data.level, data.rebirths)
	
	self:SetValue("money_in_backpack", UserProfileDefault.money_in_backpack)
	self:SetValue("money", UserProfileDefault.money)
	self:SetValue("level", UserProfileDefault.level)
	self:SetValue("exp", UserProfileDefault.exp)
	self:SetValue("rebirths", data.rebirths + 1)
	self:SetValue("ability_points", UserProfileDefault.ability_points)
	self:SetValue("ability_levels", table.clone(UserProfileDefault.ability_levels))
	self:SetValue("equipped_backpack", UserProfileDefault.equipped_backpack)
	self:SetValue("owned_backpacks", table.clone(UserProfileDefault.owned_backpacks))
end

function UserProfile:IncrementPlayTime(amount)
	local data = self.Data

	self:SetValue({"play_time"}, data.play_time + amount)
end

function UserProfile:AddAbilityLevel(ability, amount, metadata)
	local data = self.Data
	
	if not ability or not data.ability_levels[ability] then
		return
	end
	
	self:SetValue({"ability_levels", ability}, data.ability_levels[ability] + amount)
end

function UserProfile:IncrementLevel(amount, metadata)
	local data = self.Data

	self:SetValue({"level"}, data.level + amount)
	print(`{self.Tags.player} is now level {data.level}.`)	
end

function UserProfile:AddExp(amount)
	local data = self.Data
	local requiredExp = getRequiredExp(data.level, data.rebirths)

	-- [BETA REMOVAL]
	--if data.level + 1 > 99 then
	--	return
	--end

	self:SetValue({"exp"}, math.clamp(data.exp + amount, 0, requiredExp))
	if CanLevelUp(self) then
		LevelUp(self)
	end

	print(`{self.Tags.player} now has {data.exp}/{requiredExp} experience points.`)
end

return UserProfile
