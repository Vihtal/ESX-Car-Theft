

Config = {}

-- Minimum police required online for missions
Config.RequiredPolice = 1 

Config.NPC = {
	model = 's_m_m_highsec_01',
	coords = vector4(909.3868, -1516.907, 29.55, 148.25) 
}

Config.DeliveryNPC = {
	model = 's_m_m_highsec_02',
	coords = vector4(646.1975, 137.2751, 90.3215, 222.28)
}

Config.Difficulties = {
	['easy'] = {
		carModels = {'blista', 'panto', 'rhapsody'},
		pedModels = {'g_m_y_mexgoon_01'},
		reward = 500 --cash amount
	},
	['medium'] = {
		carModels = {'sultan', 'sentinel', 'dominator'},
		pedModels = {'g_m_y_mexgoon_02', 'g_m_y_mexgoon_03'},
		reward = 1500
	},
	['hard'] = {
		carModels = {'comet2', 'pariah', 'italigtb'},
		pedModels = {'g_m_y_ballaorig_01', 'g_m_y_ballaeast_01', 'g_m_y_ballasout_01'},
		reward = 4000
	}
}

Config.CarSpawn = {
	easy = {
		vector4(112.0465, -1947.0021, 20.702, 323.0),
		vector4(868.6602, -73.7977, 78.7641, 319.88),
		vector4(1044.2234, -2130.2275, 32.7348, 262.52)
	},
	medium = {
		vector4(-185.8986, -1974.3345, 27.6204, 92.97),
		vector4(-1710.0885, 54.7443, 66.1209, 283.95),
		vector4(-2314.739, 449.7988, 174.4666, 178.02)
	},
	hard = {
		vector4(416.7881, -635.9319, 28.5001, 87.76),
		vector4(-1620.6832, -879.0703, 9.4259, 136.24),
		vector4(-811.0483, -1311.4252, 5.0004, 172.97)   
	}
}

Config.RewardType = 'cash' -- options: 'cash', 'item', 'both'
Config.RewardItems = {
	easy = {item = 'lockpick', count = 1},
	medium = {item = 'boosterpack', count = 1},
	hard = {item = 'weapon_pistol', count = 1}
}

Config.RequireLockpick = true -- Plays lockpick minigame require item to unlock car, false: no item needed
Config.LockpickItem = 'lockpick' -- item required to unlock (can be changed)


Config.GiveCarKeys = false -- false unless using wasabi carlock

-- Blip for mission NPC
Config.ShowStartNPCBlip = true -- Set to true to show a blip for the mission NPC
Config.StartNPCBlip = {
	sprite = 835, 
	color = 46,   
	scale = 0.8,  
	name = 'Car Theft'
}
