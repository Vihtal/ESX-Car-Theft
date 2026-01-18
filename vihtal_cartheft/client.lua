local ESX = exports['es_extended']:getSharedObject() 

local activeMission = {
	vehicle = nil,
	carBlip = nil,
	deliveryBlip = nil,
	hostilePeds = {},
	deliveryNpc = nil,
	difficulty = nil,
	locationIndex = nil
}

local activeLocations = {}
local globalDeliveryNpc = nil


RegisterNetEvent('car_theft:requestStartMission', function(args)

	if activeMission.vehicle or activeMission.carBlip or activeMission.deliveryBlip then
		exports.ox_lib:notify({
			title = 'Car Theft',
			description = 'You are already on a mission! Complete or cancel it first.',
			type = 'error'
		})
		return
	end
	TriggerServerEvent('car_theft:requestStartMission', args.difficulty, args.locationIndex)
end)


RegisterNetEvent('car_theft:locationInUse', function()
	exports.ox_lib:notify({
		title = 'Car Theft',
		description = 'This location is currently in use by another player!',
		type = 'error'
	})
end)


RegisterNetEvent('car_theft:startMissionApproved', function(difficulty, locationIndex)
	TriggerEvent('car_theft:startMission', {difficulty = difficulty, locationIndex = locationIndex})
end)


CreateThread(function()
	
	RequestModel(Config.NPC.model)
	while not HasModelLoaded(Config.NPC.model) do Wait(10) end
	npc = CreatePed(4, Config.NPC.model, Config.NPC.coords.x, Config.NPC.coords.y, Config.NPC.coords.z, Config.NPC.coords.w, false, true)
	FreezeEntityPosition(npc, true)
	SetEntityInvincible(npc, true)
	SetBlockingOfNonTemporaryEvents(npc, true)

	exports['ox_target']:addLocalEntity(npc, {
		{
			label = 'Start Car Theft Mission',
			icon = 'fa-car',
			onSelect = function()
				lib.registerContext({
					id = 'car_theft_menu',
					title = 'Choose Mission Difficulty',
					options = {
						{
							title = 'Easy',
							description = 'Low risk, low reward',
							event = 'car_theft:chooseLocation',
							args = 'easy'
						},
						{
							title = 'Medium',
							description = 'Medium risk, medium reward',
							event = 'car_theft:chooseLocation',
							args = 'medium'
						},
						{
							title = 'Hard',
							description = 'High risk, high reward',
							event = 'car_theft:chooseLocation',
							args = 'hard'
						},
						{
							title = 'Cancel Job',
							description = 'Cancel your current car theft mission',
							event = 'car_theft:cancelMission'
						}
					}
				})
				lib.showContext('car_theft_menu')
			end
		}
	})

RegisterNetEvent('car_theft:cancelMission', function()
	
	if activeMission.difficulty and activeMission.locationIndex then
		if activeLocations[activeMission.difficulty] then
			activeLocations[activeMission.difficulty][activeMission.locationIndex] = nil
		end
		TriggerServerEvent('car_theft:freeLocation', activeMission.difficulty, activeMission.locationIndex)
	end
	
	if activeMission.vehicle and DoesEntityExist(activeMission.vehicle) then
		DeleteEntity(activeMission.vehicle)
	end
	activeMission.vehicle = nil
	
	if activeMission.carBlip and DoesBlipExist(activeMission.carBlip) then
		RemoveBlip(activeMission.carBlip)
	end
	activeMission.carBlip = nil
	
	if activeMission.deliveryBlip and DoesBlipExist(activeMission.deliveryBlip) then
		RemoveBlip(activeMission.deliveryBlip)
	end
	activeMission.deliveryBlip = nil
	
	if activeMission.hostilePeds then
		for _, ped in ipairs(activeMission.hostilePeds) do
			if ped and DoesEntityExist(ped) then DeleteEntity(ped) end
		end
	end
	activeMission.hostilePeds = nil
	
	activeMission.difficulty = nil
	activeMission.locationIndex = nil
	activeMission._lastTextUI = nil
	exports.ox_lib:hideTextUI()
	lib.notify({title = 'Car Theft', description = 'Mission cancelled.', type = 'error'})
end)

	
	if Config.ShowStartNPCBlip then
		local blip = AddBlipForCoord(Config.NPC.coords.x, Config.NPC.coords.y, Config.NPC.coords.z)
		SetBlipSprite(blip, Config.StartNPCBlip.sprite)
		SetBlipColour(blip, Config.StartNPCBlip.color)
		SetBlipScale(blip, Config.StartNPCBlip.scale)
		SetBlipAsShortRange(blip, true)
		BeginTextCommandSetBlipName('STRING')
		AddTextComponentString(Config.StartNPCBlip.name)
		EndTextCommandSetBlipName(blip)
	end

	
	RequestModel(Config.DeliveryNPC.model)
	while not HasModelLoaded(Config.DeliveryNPC.model) do Wait(10) end
	deliveryNpc = CreatePed(4, Config.DeliveryNPC.model, Config.DeliveryNPC.coords.x, Config.DeliveryNPC.coords.y, Config.DeliveryNPC.coords.z, Config.DeliveryNPC.coords.w, false, true)
	FreezeEntityPosition(deliveryNpc, true)
	SetEntityInvincible(deliveryNpc, true)
	SetBlockingOfNonTemporaryEvents(deliveryNpc, true)
end)

RegisterNetEvent('car_theft:chooseLocation', function(difficulty)
		
		if activeMission.vehicle or activeMission.carBlip or activeMission.deliveryBlip then
			exports.ox_lib:notify({
				title = 'Car Theft',
				description = 'You are already on a mission! Complete or cancel it first.',
				type = 'error'
			})
			return
		end
	local locations = Config.CarSpawn[difficulty]
	local options = {}
	for i, loc in ipairs(locations) do
		table.insert(options, {
			title = ('Location %d'):format(i),
			
			event = 'car_theft:requestStartMission',
			args = {difficulty = difficulty, locationIndex = i}
		})
	end
	lib.registerContext({
		id = 'car_theft_location_menu',
		title = 'Choose Spawn Location',
		options = options
	})
	lib.showContext('car_theft_location_menu')
end)

RegisterNetEvent('car_theft:startMission', function(args)
		
		if activeMission.vehicle or activeMission.carBlip or activeMission.deliveryBlip then
			exports.ox_lib:notify({
				title = 'Car Theft',
				description = 'You are already on a mission! Complete or cancel it first.',
				type = 'error'
			})
			return
		end
	
	local difficulty = args.difficulty
	local locationIndex = tonumber(args.locationIndex)
	activeMission.difficulty = difficulty
	activeMission.locationIndex = locationIndex
	if not locationIndex or locationIndex < 1 or locationIndex > #Config.CarSpawn[difficulty] then
		locationIndex = 1
	end
	
	local carSpawn = Config.CarSpawn[difficulty][locationIndex]
	

	lib.callback('car_theft:getOnlinePoliceCount', false, function(policeCount)
		local required = (Config.RequiredPolice ~= nil) and Config.RequiredPolice or 1
		if policeCount < required then
			exports.ox_lib:notify({
				title = 'Car Theft',
				description = 'Not enough police online! Required: ' .. required,
				type = 'error'
			})
			return
		end
		lib.notify({
			title = 'Car Theft',
			description = 'Mission started: ' .. difficulty,
			type = 'info'
		})
		TriggerServerEvent('car_theft:startMissionServer', difficulty)

		local diff = Config.Difficulties[difficulty]
		local carModel = diff.carModels[math.random(#diff.carModels)]
		local carSpawn = Config.CarSpawn[difficulty][locationIndex]

		RequestModel(carModel)
		while not HasModelLoaded(carModel) do Wait(10) end
		print(('DEBUG: Spawning vehicle at %.2f, %.2f, %.2f, %.2f'):format(carSpawn.x, carSpawn.y, carSpawn.z, carSpawn.w))
		local vehicle = CreateVehicle(carModel, carSpawn.x, carSpawn.y, carSpawn.z, carSpawn.w, true, false)
		local pos = GetEntityCoords(vehicle)
		print(('DEBUG: Vehicle actual position after spawn: %.4f, %.4f, %.4f'):format(pos.x, pos.y, pos.z))
		SetVehicleDoorsLocked(vehicle, 2)

		local unlocked = false

		local carBlip = AddBlipForEntity(vehicle)
		SetBlipSprite(carBlip, 225)
		SetBlipColour(carBlip, 5)
		SetBlipScale(carBlip, 1.0)
		BeginTextCommandSetBlipName('STRING')
		AddTextComponentString('Target Vehicle')
		EndTextCommandSetBlipName(carBlip)

		local vehCoords = GetEntityCoords(vehicle)
		SetNewWaypoint(vehCoords.x, vehCoords.y)

		local hostilePeds = {}
		local groupHash = GetHashKey('MISSION_PED_GROUP')
		AddRelationshipGroup('MISSION_PED_GROUP')
		SetRelationshipBetweenGroups(0, groupHash, groupHash)
		SetRelationshipBetweenGroups(5, groupHash, GetHashKey('PLAYER'))
		for i, pedModel in ipairs(diff.pedModels) do
			RequestModel(pedModel)
			while not HasModelLoaded(pedModel) do Wait(10) end
			local offset = i * 2.0
			local pedX = carSpawn.x + offset
			local pedY = carSpawn.y + offset
			local pedZ = carSpawn.z
			local ped = CreatePed(4, pedModel, pedX, pedY, pedZ, 0.0, true, true)
			SetPedRelationshipGroupHash(ped, groupHash)
			GiveWeaponToPed(ped, GetHashKey('WEAPON_PISTOL'), 100, false, true)
			TaskCombatPed(ped, PlayerPedId(), 0, 16)
			table.insert(hostilePeds, ped)
		end

		activeMission.vehicle = vehicle
		activeMission.carBlip = carBlip
		activeMission.hostilePeds = hostilePeds
		activeMission.deliveryBlip = nil
		activeMission.deliveryNpc = deliveryNpc
		activeMission.difficulty = difficulty
		activeMission.locationIndex = locationIndex

		exports.ox_lib:notify({
			title = 'Car Theft',
			description = 'Steal the car and deliver it to the drop-off NPC!',
			type = 'info'
		})

		local delivered = false
		local deliveryBlip = nil
		CreateThread(function()
			local lastPromptState = false
			while not delivered do
				local waitTime = 10
				local playerPed = PlayerPedId()
				local playerCoords = GetEntityCoords(playerPed)
				local carCoords = GetEntityCoords(vehicle)
				if not unlocked then
					local inPrompt = #(playerCoords - carCoords) < 3.0
					local promptType = Config.RequireLockpick and 'lockpick' or 'unlock'
					if inPrompt and not lastPromptState then
						exports.ox_lib:showTextUI(Config.RequireLockpick and 'Press [E] to use lockpick' or 'Press [E] to unlock vehicle')
						activeMission._lastTextUI = promptType
						lastPromptState = true
					elseif not inPrompt and lastPromptState then
						exports.ox_lib:hideTextUI()
						activeMission._lastTextUI = nil
						lastPromptState = false
					end
					if inPrompt and IsControlJustReleased(0, 38) then
						if Config.RequireLockpick then
							lib.callback('car_theft:hasItem', false, function(hasItem)
								if hasItem then
									local success = lib.skillCheck({'easy', 'medium', 'medium'}, {'w', 'a', 's', 'd'})
									if success then
										SetVehicleDoorsLocked(vehicle, 1)
										unlocked = true
										if activeMission._lastTextUI then
											exports.ox_lib:hideTextUI()
											activeMission._lastTextUI = nil
											lastPromptState = false
										end
										exports.ox_lib:notify({title = 'Car Theft', description = 'Vehicle unlocked!', type = 'success'})
										if Config.GiveCarKeys then
											local plate = GetVehicleNumberPlateText(vehicle)
											TriggerServerEvent('car_theft:giveKeys', plate)
										end
									else
										if activeMission._lastTextUI then
											exports.ox_lib:hideTextUI()
											activeMission._lastTextUI = nil
											lastPromptState = false
										end
										exports.ox_lib:notify({title = 'Car Theft', description = 'Lockpick failed!', type = 'error'})
									end
								else
									if activeMission._lastTextUI then
										exports.ox_lib:hideTextUI()
										activeMission._lastTextUI = nil
										lastPromptState = false
									end
									exports.ox_lib:notify({title = 'Car Theft', description = 'You need a lockpick!', type = 'error'})
								end
							end, Config.LockpickItem)
						else
							SetVehicleDoorsLocked(vehicle, 1)
							unlocked = true
							if activeMission._lastTextUI then
								exports.ox_lib:hideTextUI()
								activeMission._lastTextUI = nil
								lastPromptState = false
							end
							exports.ox_lib:notify({title = 'Car Theft', description = 'Vehicle unlocked!', type = 'success'})
							if Config.GiveCarKeys then
								local plate = GetVehicleNumberPlateText(vehicle)
								TriggerServerEvent('car_theft:giveKeys', plate)
							end
						end
					end
					if not inPrompt then
						waitTime = 200
					end
				elseif unlocked and IsPedInVehicle(playerPed, vehicle, false) then
					if DoesBlipExist(carBlip) then
						RemoveBlip(carBlip)
					end
					if not deliveryBlip then
						local deliveryCoords = Config.DeliveryNPC.coords
						deliveryBlip = AddBlipForCoord(deliveryCoords.x, deliveryCoords.y, deliveryCoords.z)
						SetBlipSprite(deliveryBlip, 280)
						SetBlipColour(deliveryBlip, 2)
						SetBlipScale(deliveryBlip, 1.0)
						BeginTextCommandSetBlipName('STRING')
						AddTextComponentString('Drop-off Location')
						EndTextCommandSetBlipName(deliveryBlip)
						SetNewWaypoint(deliveryCoords.x, deliveryCoords.y)
						activeMission.deliveryBlip = deliveryBlip
					end
					local deliveryCoords = vector3(Config.DeliveryNPC.coords.x, Config.DeliveryNPC.coords.y, Config.DeliveryNPC.coords.z)
					if #(playerCoords - deliveryCoords) < 5.0 then
						delivered = true
						TaskLeaveVehicle(playerPed, vehicle, 0)
						Wait(1500)
						local npcCoords = GetEntityCoords(deliveryNpc)
						TaskGoToEntity(playerPed, deliveryNpc, -1, 1.0, 2.0, 1073741824, 0)
						local reached = false
						for i = 1, 100 do
							Wait(20)
							local playerCoords = GetEntityCoords(playerPed)
							if #(playerCoords - npcCoords) < 1.5 then
								reached = true
								break
							end
						end
						if reached then
							local dict = 'mp_ped_interaction'
							local animA = 'handshake_guy_a'
							local animB = 'handshake_guy_b'
							RequestAnimDict(dict)
							while not HasAnimDictLoaded(dict) do Wait(10) end
							TaskPlayAnim(playerPed, dict, animA, 8.0, -8.0, 2000, 1, 0, false, false, false)
							TaskPlayAnim(deliveryNpc, dict, animB, 8.0, -8.0, 2000, 1, 0, false, false, false)
							Wait(2000)
						end
						DoScreenFadeOut(1000)
						Wait(1200)
						TriggerServerEvent('car_theft:giveReward', difficulty)
						Wait(800)
						DoScreenFadeIn(1000)
						if DoesBlipExist(deliveryBlip) then RemoveBlip(deliveryBlip) end
						exports.ox_lib:notify({title = 'Car Theft', description = 'Mission complete! Reward received.', type = 'success'})
						if activeMission.difficulty and activeMission.locationIndex then
							TriggerServerEvent('car_theft:freeLocation', activeMission.difficulty, activeMission.locationIndex)
						end
					end
				end
				Wait(waitTime)
			end
			if DoesEntityExist(vehicle) then DeleteEntity(vehicle) end
			for _, ped in ipairs(hostilePeds) do
				if DoesEntityExist(ped) then DeleteEntity(ped) end
			end
			activeMission.vehicle = nil
			activeMission.carBlip = nil
			activeMission.hostilePeds = nil
			activeMission.deliveryBlip = nil
		end)
	end)
end)

CreateThread(function()
	local wasDead = false
	while true do
		Wait(500)
		local playerPed = PlayerPedId()
		if IsEntityDead(playerPed) then
			if not wasDead then
				wasDead = true
				
				if activeMission and (activeMission.vehicle or activeMission.carBlip or activeMission.deliveryBlip) then
					TriggerEvent('car_theft:cancelMission')
				end
			end
		else
			wasDead = false
		end
	end
	end)
