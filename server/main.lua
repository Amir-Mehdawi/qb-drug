local QBCore = exports[Config.CoreName]:GetCoreObject()

if Config.Inventory == 'ox' then
    exports('special_drug', function(event, item, inventory, slot, data)
        if event == 'usingItem' then
            local src = inventory.id
            TriggerClientEvent('amirdrugs:client:useDrug', src)
        end
    end)
else
    QBCore.Functions.CreateUseableItem(Config.ItemName, function(source, item)
        local Player = QBCore.Functions.GetPlayer(source)
        if not Player then return end
        
        Player.Functions.RemoveItem(Config.ItemName, 1)
        TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[Config.ItemName], 'remove')
        TriggerClientEvent('amirdrugs:client:useDrug', source)
    end)
end

RegisterNetEvent('amirdrugs:server:returnItem', function()
    local src = source
    
    if Config.Inventory == 'ox' then
        exports.ox_inventory:AddItem(src, Config.ItemName, 1)
    else
        local Player = QBCore.Functions.GetPlayer(src)
        if not Player then return end
        
        Player.Functions.AddItem(Config.ItemName, 1)
        TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[Config.ItemName], 'add')
    end
end)

RegisterNetEvent('amirdrugs:server:removeItem', function()
    local src = source
    
    if Config.Inventory == 'ox' then
        exports.ox_inventory:RemoveItem(src, Config.ItemName, 1)
    else
        local Player = QBCore.Functions.GetPlayer(src)
        if not Player then return end
        
        Player.Functions.RemoveItem(Config.ItemName, 1)
        TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[Config.ItemName], 'remove')
    end
end)
