fx_version 'cerulean'
game 'gta5'

description 'ESX Medical Equipment with Injury Detection and Discord Webhooks created by CrypticTM'

shared_script 'config.lua'

client_scripts {
    '@es_extended/imports.lua',
    'client/main.lua'
}

server_scripts {
    '@es_extended/locale.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

lua54 'yes'
