local RESOURCE_NAME = GetCurrentResourceName()
local DATA_FILE = 'data/vehicles.json'

local SavedStates = {}

local function ensureDataFile()
    local raw = LoadResourceFile(RESOURCE_NAME, DATA_FILE)
    if not raw or raw == '' then
        SaveResourceFile(RESOURCE_NAME, DATA_FILE, '{}', -1)
        SavedStates = {}
        return
    end

    local ok, decoded = pcall(json.decode, raw)
    if ok and type(decoded) == 'table' then
        SavedStates = decoded
    else
        SavedStates = {}
        SaveResourceFile(RESOURCE_NAME, DATA_FILE, '{}', -1)
    end
end

local function saveDataFile()
    SaveResourceFile(RESOURCE_NAME, DATA_FILE, json.encode(SavedStates, { indent = true }), -1)
end

local function normalizePlate(plate)
    if not plate then
        return nil
    end

    plate = plate:gsub('^%s+', ''):gsub('%s+$', '')
    plate = plate:upper()
    return plate ~= '' and plate or nil
end

local function getIdentifierFromPlate(plate)
    if Config.IdentifierMode ~= 'plate' then
        return nil
    end

    return normalizePlate(plate)
end

local function getSavedState(identifier, model)
    local state = SavedStates[identifier]
    if state then
        return state
    end

    local cfg = Shared.GetVehicleConfig(model)
    if not cfg then
        return nil
    end

    local camber = Shared.ComputeAutoCamber(cfg, cfg.defaultHeight)
    return Shared.BuildState(model, cfg.defaultHeight, camber)
end

local function setSavedState(identifier, model, height, camber)
    SavedStates[identifier] = Shared.BuildState(model, height, camber)
    saveDataFile()
end

CreateThread(function()
    ensureDataFile()
    Shared.DebugPrint('Loaded saved air ride states:', json.encode(SavedStates))
end)

RegisterNetEvent('pp_airride:server:requestState', function(netId, plate, model)
    local src = source
    local identifier = getIdentifierFromPlate(plate)
    local cfg = Shared.GetVehicleConfig(model)

    if not identifier or not cfg then
        TriggerClientEvent('pp_airride:client:applyState', src, netId, nil)
        return
    end

    local state = getSavedState(identifier, model)
    TriggerClientEvent('pp_airride:client:applyState', src, netId, state)
end)

RegisterNetEvent('pp_airride:server:setState', function(netId, plate, model, payload)
    local src = source
    local identifier = getIdentifierFromPlate(plate)
    local cfg = Shared.GetVehicleConfig(model)

    if not identifier or not cfg or type(payload) ~= 'table' then
        return
    end

    local height = Shared.Clamp(tonumber(payload.height) or cfg.defaultHeight, cfg.minHeight, cfg.maxHeight)
    local camber = Shared.ComputeAutoCamber(cfg, height)

    setSavedState(identifier, model, height, camber)

    TriggerClientEvent('pp_airride:client:updateState', -1, netId, {
        identifier = identifier,
        model = tostring(model),
        height = height,
        camber = camber
    })

    Shared.DebugPrint(('Player %s set %s to h=%.3f c=%.3f'):format(src, identifier, height, camber))
end)

RegisterNetEvent('pp_airride:server:getKnownStates', function()
    local src = source
    TriggerClientEvent('pp_airride:client:receiveKnownStates', src, SavedStates)
end)
