ESX = exports["es_extended"]:getSharedObject()

function sendToDiscord(title, message, color)
    local content = {{
        ["color"] = color,
        ["title"] = title,
        ["description"] = message,
        ["footer"] = {{
            ["text"] = os.date("Log time: %Y-%m-%d %H:%M:%S")
        }}
    }}
    PerformHttpRequest(Config.WebhookURL, function(err, text, headers) end, 'POST',
        json.encode({username = "EMS Logger", embeds = content}), { ['Content-Type'] = 'application/json' })
end

RegisterServerEvent('esx_medical:healPlayer')
AddEventHandler('esx_medical:healPlayer', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    TriggerClientEvent('esx_basicneeds:healPlayer', source, Config.TraumaKitHealth)
    sendToDiscord("EMS Trauma Kit Used", ("**%s** healed using a trauma kit."):format(xPlayer.getName()), 3066993)
end)

RegisterServerEvent('esx_medical:scanPlayer')
AddEventHandler('esx_medical:scanPlayer', function(targetId)
    local xPlayer = ESX.GetPlayerFromId(source)
    local target = ESX.GetPlayerFromId(targetId)

    if target then
        local health = GetEntityHealth(GetPlayerPed(targetId))
        TriggerClientEvent('esx:showNotification', source, ('~b~Scan Result:~s~ %s HP'):format(health))
        sendToDiscord("EMS Scan", ("**%s** scanned **%s** - HP: %s"):format(xPlayer.getName(), target.getName(), health), 3447003)
    end
end)

RegisterServerEvent('esx_medical:registerInjury')
AddEventHandler('esx_medical:registerInjury', function(type)
    local src = source
    if Config.Injuries[type] then
        TriggerClientEvent('esx_medical:setInjury', src, type)
        sendToDiscord("Injury Detected", ("**%s** has a new injury: **%s**"):format(GetPlayerName(src), Config.Injuries[type].label), 15158332)
    end
end)
