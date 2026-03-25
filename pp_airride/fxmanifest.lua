fx_version 'cerulean'
game 'gta5'

lua54 'yes'

name 'pp_airride'
author 'OpenAI & Polarbearr'
description 'Standalone synced persistent air ride / ride height controller with commands, keybinds, controller support, and optional camber'
version '1.0.0'

shared_scripts {
    'config.lua',
    'shared.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

files {
    'data/vehicles.json'
}
