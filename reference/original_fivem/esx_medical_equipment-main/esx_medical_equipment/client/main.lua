ESX = exports["es_extended"]:getSharedObject()

local activeInjuries = {}
local lastHealth = nil

RegisterNetEvent('esx_medical:setInjury')
AddEventHandler('esx_medical:setInjury', function(type)
    activeInjuries[type] = true
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if next(activeInjuries) then
            local text = ""
            for injury, _ in pairs(activeInjuries) do
                local info = Config.Injuries[injury]
                if info then
                    text = text .. "~" .. info.color .. "~[" .. info.label .. "]~s~ "
                end
            end
            SetTextFont(0)
            SetTextProportional(1)
            SetTextScale(0.5, 0.5)
            SetTextColour(255, 255, 255, 215)
            SetTextOutline()
            BeginTextCommandDisplayText("STRING")
            AddTextComponentSubstringPlayerName(text)
            EndTextCommandDisplayText(0.015, 0.8)
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1500)
        local ped = PlayerPedId()
        local health = GetEntityHealth(ped)

        if lastHealth ~= nil then
            local damage = lastHealth - health

            if damage > 15 then
                if IsPedFalling(ped) or IsPedRagdoll(ped) then
                    TriggerServerEvent('esx_medical:registerInjury', 'brokenLeg')
                elseif HasPedBeenDamagedByWeapon(ped, 0, 2) then
                    TriggerServerEvent('esx_medical:registerInjury', 'bleeding')
                else
                    TriggerServerEvent('esx_medical:registerInjury', 'concussion')
                end
            end
        end

        lastHealth = health
        ClearEntityLastDamageEntity(ped)
    end
end)
