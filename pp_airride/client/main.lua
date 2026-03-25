local LastKnownStates = {}
local ActiveTargets = {}
local HoldTimers = {
    up = 0,
    down = 0
}

local function normalizePlate(plate)
    if not plate then
        return nil
    end

    plate = plate:gsub('^%s+', ''):gsub('%s+$', '')
    plate = plate:upper()
    return plate ~= '' and plate or nil
end

local function getVehicleIdentifier(vehicle)
    if not DoesEntityExist(vehicle) then
        return nil
    end

    if Config.IdentifierMode == 'plate' then
        return normalizePlate(GetVehicleNumberPlateText(vehicle))
    end

    return nil
end

local function getVehicleConfigForEntity(vehicle)
    if not DoesEntityExist(vehicle) then
        return nil
    end

    return Shared.GetVehicleConfig(GetEntityModel(vehicle))
end

local function getVehicleSpeedMph(vehicle)
    return GetEntitySpeed(vehicle) * 2.236936
end

local function canAdjustVehicle(vehicle)
    if not DoesEntityExist(vehicle) then
        return false
    end

    local ped = PlayerPedId()

    if Config.AllowDriverOnly and GetPedInVehicleSeat(vehicle, -1) ~= ped then
        return false
    end

    if Config.RequireEngineOn and not GetIsVehicleEngineRunning(vehicle) then
        return false
    end

    if not Config.AllowWhileMoving and getVehicleSpeedMph(vehicle) > 1.0 then
        return false
    end

    if getVehicleSpeedMph(vehicle) > Config.MaxSpeedMphForAdjustment then
        return false
    end

    return true
end

local function getCurrentStateForVehicle(vehicle)
    local identifier = getVehicleIdentifier(vehicle)
    local model = GetEntityModel(vehicle)
    local cfg = Shared.GetVehicleConfig(model)
    if not cfg then
        return nil
    end

    local known = identifier and LastKnownStates[identifier] or nil
    if known then
        return {
            height = known.height or cfg.defaultHeight,
            camber = known.camber or Shared.ComputeAutoCamber(cfg, known.height or cfg.defaultHeight)
        }
    end

    local defaultCamber = Shared.ComputeAutoCamber(cfg, cfg.defaultHeight)
    return {
        height = cfg.defaultHeight,
        camber = defaultCamber
    }
end

local function cacheVehicleState(vehicle, state)
    local identifier = getVehicleIdentifier(vehicle)
    if identifier then
        LastKnownStates[identifier] = {
            model = tostring(GetEntityModel(vehicle)),
            height = Shared.Round(state.height or 0.0, 3),
            camber = Shared.Round(state.camber or 0.0, 3)
        }
    end
end

local function shouldApplyCamberToWheel(cfg, wheelIndex)
    if not cfg or not cfg.camber or not cfg.camber.enabled then
        return false
    end

    if cfg.camber.frontOnly then
        return wheelIndex == 0 or wheelIndex == 1
    end

    if cfg.camber.rearOnly then
        return wheelIndex == 2 or wheelIndex == 3
    end

    return true
end

local function setVehicleCamber(vehicle, cfg, camber)
    if not DoesEntityExist(vehicle) or not cfg or not cfg.camber or not cfg.camber.enabled then
        return
    end

    local wheelCount = GetVehicleNumberOfWheels(vehicle)
    local maxIndex = wheelCount - 1
    if maxIndex < 0 then
        return
    end

    -- In practice, inward/negative-looking camber on most GTA/FiveM vehicles
    -- needs left wheels rotated negative and right wheels rotated positive.
    -- The saved camber value itself can stay negative for "more tuck when lower";
    -- we use only its magnitude here and mirror by side.
    local magnitude = math.abs(camber)

    local leftSign = -1.0
    local rightSign = 1.0

    if cfg.camber.invertSides then
        leftSign = 1.0
        rightSign = -1.0
    end

    for wheelIndex = 0, maxIndex do
        if shouldApplyCamberToWheel(cfg, wheelIndex) then
            local isLeft = wheelIndex == 0 or wheelIndex == 2
            local signed = isLeft and (magnitude * leftSign) or (magnitude * rightSign)
            SetVehicleWheelYRotation(vehicle, wheelIndex, signed)
        else
            SetVehicleWheelYRotation(vehicle, wheelIndex, 0.0)
        end
    end
end

local function ensureTarget(vehicle, state)
    local netId = VehToNet(vehicle)
    if not ActiveTargets[netId] then
        ActiveTargets[netId] = {
            height = state.height,
            camber = state.camber,
            currentHeight = state.height,
            currentCamber = state.camber
        }
    else
        ActiveTargets[netId].height = state.height
        ActiveTargets[netId].camber = state.camber
    end
end

local function requestVehicleState(vehicle)
    if not DoesEntityExist(vehicle) then
        return
    end

    local model = GetEntityModel(vehicle)
    local cfg = Shared.GetVehicleConfig(model)
    if not cfg then
        return
    end

    TriggerServerEvent('pp_airride:server:requestState', VehToNet(vehicle), GetVehicleNumberPlateText(vehicle), model)
end

local function setVehicleState(vehicle, requestedHeight)
    if not DoesEntityExist(vehicle) then
        return
    end

    local model = GetEntityModel(vehicle)
    local cfg = Shared.GetVehicleConfig(model)
    if not cfg then
        return
    end

    local clampedHeight = Shared.Clamp(requestedHeight, cfg.minHeight, cfg.maxHeight)
    local computedCamber = Shared.ComputeAutoCamber(cfg, clampedHeight)
    local newState = {
        height = Shared.Round(clampedHeight, 3),
        camber = Shared.Round(computedCamber, 3)
    }

    cacheVehicleState(vehicle, newState)
    ensureTarget(vehicle, newState)
    TriggerServerEvent('pp_airride:server:setState', VehToNet(vehicle), GetVehicleNumberPlateText(vehicle), model, newState)

end

local function adjustCurrentVehicleHeight(delta)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle == 0 or not canAdjustVehicle(vehicle) then
        return
    end

    local state = getCurrentStateForVehicle(vehicle)
    if not state then
        return
    end

    setVehicleState(vehicle, state.height + delta)
end

local function resetCurrentVehicleHeight()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle == 0 or not canAdjustVehicle(vehicle) then
        return
    end

    local cfg = getVehicleConfigForEntity(vehicle)
    if not cfg then
        return
    end

    setVehicleState(vehicle, cfg.defaultHeight)
end


RegisterNetEvent('pp_airride:client:applyState', function(netId, state)
    if not state then
        return
    end

    local vehicle = NetToVeh(netId)
    if not DoesEntityExist(vehicle) then
        return
    end

    cacheVehicleState(vehicle, state)
    ensureTarget(vehicle, state)
end)

RegisterNetEvent('pp_airride:client:updateState', function(netId, state)
    local vehicle = NetToVeh(netId)

    if DoesEntityExist(vehicle) then
        cacheVehicleState(vehicle, state)
        ensureTarget(vehicle, state)
        return
    end

    if state and state.identifier then
        LastKnownStates[state.identifier] = {
            model = state.model,
            height = Shared.Round(state.height or 0.0, 3),
            camber = Shared.Round(state.camber or 0.0, 3)
        }
    end
end)

RegisterNetEvent('pp_airride:client:receiveKnownStates', function(states)
    LastKnownStates = states or {}
end)

RegisterCommand(Config.Commands.Up, function()
    do
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    local cfg = vehicle ~= 0 and getVehicleConfigForEntity(vehicle) or nil
    adjustCurrentVehicleHeight(-((cfg and cfg.step or Config.DefaultStep)))
end
end, false)

RegisterCommand(Config.Commands.Down, function()
    do
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    local cfg = vehicle ~= 0 and getVehicleConfigForEntity(vehicle) or nil
    adjustCurrentVehicleHeight((cfg and cfg.step or Config.DefaultStep))
end
end, false)

RegisterCommand(Config.Commands.Reset, function()
    resetCurrentVehicleHeight()
end, false)


RegisterKeyMapping(Config.Commands.Up, 'Air Ride - Raise', 'keyboard', Config.Keybinds.Up)
RegisterKeyMapping(Config.Commands.Down, 'Air Ride - Lower', 'keyboard', Config.Keybinds.Down)
RegisterKeyMapping(Config.Commands.Reset, 'Air Ride - Reset', 'keyboard', Config.Keybinds.Reset)

CreateThread(function()
    TriggerServerEvent('pp_airride:server:getKnownStates')
end)

CreateThread(function()
    local lastVehicle = 0

    while true do
        Wait(500)

        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)

        if vehicle ~= 0 and vehicle ~= lastVehicle then
            lastVehicle = vehicle
            requestVehicleState(vehicle)
        elseif vehicle == 0 then
            lastVehicle = 0
        end
    end
end)

CreateThread(function()
    while true do
        Wait(Config.ControlTickMs)

        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)

        if vehicle ~= 0 and getVehicleConfigForEntity(vehicle) and canAdjustVehicle(vehicle) then
            local cfg = getVehicleConfigForEntity(vehicle)

            if IsControlJustPressed(0, Config.Controller.Up) then
                adjustCurrentVehicleHeight(-cfg.step)
                HoldTimers.up = GetGameTimer() + Config.HoldRepeatMs
            elseif IsControlPressed(0, Config.Controller.Up) and GetGameTimer() >= HoldTimers.up then
                adjustCurrentVehicleHeight(-cfg.step)
                HoldTimers.up = GetGameTimer() + Config.HoldRepeatMs
            elseif IsControlJustReleased(0, Config.Controller.Up) then
                HoldTimers.up = 0
            end

            if IsControlJustPressed(0, Config.Controller.Down) then
                adjustCurrentVehicleHeight(cfg.step)
                HoldTimers.down = GetGameTimer() + Config.HoldRepeatMs
            elseif IsControlPressed(0, Config.Controller.Down) and GetGameTimer() >= HoldTimers.down then
                adjustCurrentVehicleHeight(cfg.step)
                HoldTimers.down = GetGameTimer() + Config.HoldRepeatMs
            elseif IsControlJustReleased(0, Config.Controller.Down) then
                HoldTimers.down = 0
            end

            if IsControlJustPressed(0, Config.Controller.Reset) then
                resetCurrentVehicleHeight()
            end
        else
            Wait(250)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(Config.AnimationTickMs)

        for netId, target in pairs(ActiveTargets) do
            local vehicle = NetToVeh(netId)
            if DoesEntityExist(vehicle) then
                local cfg = getVehicleConfigForEntity(vehicle)
                if cfg then
                    local currentHeight = target.currentHeight or target.height
                    local currentCamber = target.currentCamber or target.camber

                    local heightStep = (target.height > currentHeight) and Config.HeightLowerStep or Config.HeightRaiseStep
                    local nextHeight = currentHeight
                    if math.abs(target.height - currentHeight) <= heightStep then
                        nextHeight = target.height
                    else
                        nextHeight = currentHeight + ((target.height > currentHeight) and heightStep or -heightStep)
                    end

                    local nextCamber = currentCamber
                    if math.abs(target.camber - currentCamber) <= Config.CamberLerpStep then
                        nextCamber = target.camber
                    else
                        nextCamber = currentCamber + ((target.camber > currentCamber) and Config.CamberLerpStep or -Config.CamberLerpStep)
                    end

                    target.currentHeight = nextHeight
                    target.currentCamber = nextCamber

                    SetVehicleSuspensionHeight(vehicle, nextHeight)
                    setVehicleCamber(vehicle, cfg, nextCamber)

                    cacheVehicleState(vehicle, {
                        height = nextHeight,
                        camber = nextCamber
                    })

                    if math.abs(target.height - nextHeight) <= 0.0005 and math.abs(target.camber - nextCamber) <= 0.0005 then
                        target.currentHeight = target.height
                        target.currentCamber = target.camber
                    end
                end
            else
                ActiveTargets[netId] = nil
            end
        end
    end
end)

CreateThread(function()
    while true do
        Wait(Config.StreamReapplyIntervalMs)

        local pool = GetGamePool('CVehicle')
        for i = 1, #pool do
            local vehicle = pool[i]
            if DoesEntityExist(vehicle) then
                local cfg = getVehicleConfigForEntity(vehicle)
                if cfg then
                    local state = getCurrentStateForVehicle(vehicle)
                    if state then
                        SetVehicleSuspensionHeight(vehicle, state.height)
                        setVehicleCamber(vehicle, cfg, state.camber)
                    end
                end
            end
        end
    end
end)

