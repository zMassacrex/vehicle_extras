local function getPlayerVehicle()
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then
        return GetVehiclePedIsIn(ped, false)
    else
        local coords = GetEntityCoords(ped)
        local veh = GetClosestVehicle(coords.x, coords.y, coords.z, 6.0, 0, 70)
        return veh ~= 0 and veh or nil
    end
end

local function buildExtrasOptions(veh)
    local opts, any = {}, false

    for i = 0, 20 do
        if DoesExtraExist(veh, i) then
            any = true
            local on = IsVehicleExtraTurnedOn(veh, i) == 1 or IsVehicleExtraTurnedOn(veh, i) == true
            opts[#opts+1] = {
                title = ('Extra %02d'):format(i),
                description = on and 'ON' or 'OFF',
                onSelect = function()
                    SetVehicleExtra(veh, i, on and 1 or 0) 
                    lib.notify({
                        title = 'Extras',
                        description = ('Extra %d: %s'):format(i, on and 'OFF' or 'ON'),
                        type = 'success'
                    })
                    
                    openExtrasMenu(veh)
                end
            }
        end
    end

    if not any then return nil end

    opts[#opts+1] = { title = 'Cerrar', onSelect = function() end }
    return opts
end

function openExtrasMenu(veh)
    local options = buildExtrasOptions(veh)
    if not options then
        lib.notify({ title = 'Extras', description = 'Este vehículo no tiene extras.', type = 'error' })
        return
    end

    lib.registerContext({
        id = 'extras_menu',
        title = 'Extras del vehículo',
        canClose = true,
        options = options
    })

    lib.showContext('extras_menu')
end

RegisterCommand('extras', function()
    local veh = getPlayerVehicle()
    if not veh or not DoesEntityExist(veh) then
        return lib.notify({title='Extras', description='No hay vehículo cerca o montado.', type='error'})
    end

    local options = buildExtrasOptions(veh)
    if not options then
        return lib.notify({title='Extras', description='Este vehículo no tiene extras.', type='inform'})
    end

    lib.registerContext({
        id = 'extras_menu',
        title = 'Extras',
        options = options
    })
    lib.showContext('extras_menu')
end, false)

RegisterKeyMapping('extras', 'Abrir menú de extras', 'keyboard', 'F7')
