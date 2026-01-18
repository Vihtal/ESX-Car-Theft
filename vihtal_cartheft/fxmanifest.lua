fx_version 'cerulean'
game 'gta5'

author 'Vihtal'
description 'Car Theft Script for ESX Legacy'
version '1.0.0'

shared_script 'config.lua'
client_script 'client.lua'
server_script 'server.lua'

lua54 'yes'

shared_scripts {
	'@ox_lib/init.lua',
	'config.lua'
}
dependency 'ox_target'
