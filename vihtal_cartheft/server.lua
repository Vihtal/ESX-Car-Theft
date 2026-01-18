ESX = exports['es_extended']:getSharedObject()


local activeLocations = {
	easy = {},
	medium = {},
	hard = {}
}

RegisterNetEvent('car_theft:requestStartMission', function(difficulty, locationIndex)
	local src = source
	if not activeLocations[difficulty] then activeLocations[difficulty] = {} end
	if activeLocations[difficulty][locationIndex] then
		TriggerClientEvent('car_theft:locationInUse', src)
		return
	end

	
	local policeCount = 0
	for _, playerId in ipairs(ESX.GetPlayers()) do
		local xPlayer = ESX.GetPlayerFromId(playerId)
		if xPlayer and xPlayer.job and xPlayer.job.name == 'police' then
			policeCount = policeCount + 1
		end
	end
	local required = (Config.RequiredPolice ~= nil) and Config.RequiredPolice or 1
	if policeCount < required then
		TriggerClientEvent('ox_lib:notify', src, {
			title = 'Car Theft',
			description = 'Not enough police online! Required: ' .. required,
			type = 'error'
		})
		return
	end

	activeLocations[difficulty][locationIndex] = src
	TriggerClientEvent('car_theft:startMissionApproved', src, difficulty, locationIndex)
end)

RegisterNetEvent('car_theft:freeLocation', function(difficulty, locationIndex)
	if activeLocations[difficulty] and activeLocations[difficulty][locationIndex] then
		activeLocations[difficulty][locationIndex] = nil
	end
end)

RegisterNetEvent('car_theft:giveKeys', function(vehiclePlate)
	local src = source
	exports.wasabi_carlock:GiveKey(src, vehiclePlate)
end)

lib.callback.register('car_theft:hasItem', function(source, item)
	local xPlayer = ESX.GetPlayerFromId(source)
	local count = xPlayer.getInventoryItem(item).count
	return count and count > 0
end)

local activeMissions = {}

RegisterNetEvent('car_theft:giveReward', function(difficulty)
	local src = source
	local xPlayer = ESX.GetPlayerFromId(src)
	local rewardType = Config.RewardType
	local cash = Config.Difficulties[difficulty].reward
	local itemData = Config.RewardItems[difficulty]

	
	if not activeMissions[src] or activeMissions[src].completed then
		TriggerClientEvent('ox_lib:notify', src, {
			title = 'Car Theft',
			description = 'No active mission or already claimed!',
			type = 'error'
		})
		return
	end

	if rewardType == 'cash' or rewardType == 'both' then
		xPlayer.addMoney(cash)
		TriggerClientEvent('ox_lib:notify', src, {
			title = 'Car Theft',
			description = 'You received $' .. cash,
			type = 'success'
		})
	end
	if rewardType == 'item' or rewardType == 'both' then
		xPlayer.addInventoryItem(itemData.item, itemData.count)
		TriggerClientEvent('ox_lib:notify', src, {
			title = 'Car Theft',
			description = 'You received: ' .. itemData.count .. 'x ' .. itemData.item,
			type = 'success'
		})
	end

	
	activeMissions[src].completed = true
end)

RegisterNetEvent('car_theft:startMissionServer', function(difficulty)
	local src = source
	activeMissions[src] = {difficulty = difficulty, completed = false}
end)

AddEventHandler('playerDropped', function(reason)
	local src = source
	activeMissions[src] = nil
	
	for diff, locs in pairs(activeLocations) do
		for idx, player in pairs(locs) do
			if player == src then
				activeLocations[diff][idx] = nil
			end
		end
	end
end)


lib.callback.register('car_theft:getOnlinePoliceCount', function(source)
	local policeCount = 0
	for _, playerId in ipairs(ESX.GetPlayers()) do
		local xPlayer = ESX.GetPlayerFromId(playerId)
		if xPlayer and xPlayer.job and xPlayer.job.name == 'police' then
			policeCount = policeCount + 1
		end
	end
	return policeCount
end)
