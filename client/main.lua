local QBCore = exports[Config.CoreName]:GetCoreObject()
local isUnderEffect = false
local lastUseTime = 0
local usageCount = 0
local lastUsageReset = 0

RegisterNetEvent('amirdrugs:client:useDrug', function()
    local currentTime = GetGameTimer()
    
    if Config.Inventory == 'qb' then
        TriggerServerEvent('amirdrugs:server:removeItem')
    end
    
    if Config.Cooldown.enabled then
        local timeSinceLastUse = currentTime - lastUseTime
        if timeSinceLastUse < Config.Cooldown.time then
            local remainingTime = math.ceil((Config.Cooldown.time - timeSinceLastUse) / 1000)
            QBCore.Functions.Notify('Wait ' .. remainingTime .. ' seconds', 'error')
            TriggerServerEvent('amirdrugs:server:returnItem')
            return
        end
    end
    
    if isUnderEffect then
        QBCore.Functions.Notify('You are already under the effect', 'error')
        TriggerServerEvent('amirdrugs:server:returnItem')
        return
    end
    
    if Config.Overdose.enabled then
        if currentTime - lastUsageReset > Config.Overdose.resetTime then
            usageCount = 0
            lastUsageReset = currentTime
        end
        
        usageCount = usageCount + 1
        
        if usageCount >= Config.Overdose.minUsageForOverdose then
            local overdoseChance = math.random(1, 100)
            if overdoseChance <= Config.Overdose.chance then
                TriggerOverdose()
                lastUseTime = currentTime
                return
            end
        end
    end
    
    lastUseTime = currentTime
    PlayEatingAnimation()
end)

function TriggerOverdose()
    local ped = PlayerPedId()
    QBCore.Functions.Notify('OVERDOSE', 'error', 5000)
    StartScreenEffect('DeathFailMPDark', 0, true)
    ShakeGameplayCam('DRUNK_SHAKE', 2.0)
    SetPedToRagdoll(ped, 5000, 5000, 0, 0, 0, 0)
    
    CreateThread(function()
        for i = 1, 5 do
            Wait(1000)
            local health = GetEntityHealth(ped)
            SetEntityHealth(ped, health - Config.Overdose.damage)
        end
        
        StopScreenEffect('DeathFailMPDark')
        StopGameplayCamShaking(true)
        
        if Config.Overdose.killPlayer then
            local currentHealth = GetEntityHealth(ped)
            if currentHealth > 0 then
                SetEntityHealth(ped, 0)
            end
        end
    end)
end

function PlayEatingAnimation()
    local ped = PlayerPedId()
    
    if not Config.Animation.canMoveWhileEating then
        FreezeEntityPosition(ped, true)
    end
    
    RequestAnimDict(Config.Animation.dict)
    while not HasAnimDictLoaded(Config.Animation.dict) do
        Wait(10)
    end
    
    TaskPlayAnim(ped, Config.Animation.dict, Config.Animation.anim, 8.0, -8.0, -1, 48, 0, false, false, false)
    Wait(Config.Animation.duration)
    ClearPedTasks(ped)
    
    if not Config.Animation.canMoveWhileEating then
        FreezeEntityPosition(ped, false)
    end
    
    StartDrugEffects()
end

function StartDrugEffects()
    isUnderEffect = true
    local ped = PlayerPedId()
    
    SetPedArmour(ped, Config.Effects.armor)
    SetRunSprintMultiplierForPlayer(PlayerId(), Config.Effects.speed)
    SetSwimMultiplierForPlayer(PlayerId(), Config.Effects.speed)
    StartScreenEffect(Config.Effects.screenEffect, 0, true)
    QBCore.Functions.Notify('Effect started', 'success')
    
    if Config.Effects.infiniteStamina then
        CreateThread(function()
            while isUnderEffect do
                RestorePlayerStamina(PlayerId(), 1.0)
                Wait(0)
            end
        end)
    end
    
    SetTimeout(Config.Effects.duration, function()
        EndDrugEffects()
    end)
    
    CreateThread(function()
        local timeLeft = Config.Effects.duration / 1000
        while isUnderEffect do
            Wait(1000)
            timeLeft = timeLeft - 1
            if timeLeft <= 10 and timeLeft > 0 then
                QBCore.Functions.Notify('Effect ends in ' .. timeLeft .. 's', 'primary', 1000)
            end
        end
    end)
end

function EndDrugEffects()
    isUnderEffect = false
    local ped = PlayerPedId()
    
    StopScreenEffect(Config.Effects.screenEffect)
    SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
    SetSwimMultiplierForPlayer(PlayerId(), 1.0)
    QBCore.Functions.Notify('Effect has worn off', 'error')
end

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if isUnderEffect then
            EndDrugEffects()
        end
    end
end)
