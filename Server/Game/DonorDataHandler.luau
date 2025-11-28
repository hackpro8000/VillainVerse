local DatastoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DonorDataStore = DatastoreService:GetOrderedDataStore("Donors")

local DonorDataHandler = {}

function DonorDataHandler.incrementFor(player, amount)
	return pcall(function()
		DonorDataStore:IncrementAsync(player.UserId, amount)
	end)
end

function DonorDataHandler.getLatestList()
	return DonorDataStore:GetSortedAsync(false, 50)
end

return DonorDataHandler
