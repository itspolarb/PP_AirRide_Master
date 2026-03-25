Shared = {}

function Shared.Round(value, places)
    local power = 10 ^ (places or 0)
    return math.floor((value * power) + 0.5) / power
end

function Shared.Clamp(value, minValue, maxValue)
    if value < minValue then
        return minValue
    end
    if value > maxValue then
        return maxValue
    end
    return value
end

function Shared.GetVehicleConfig(model)
    local entry = Config.Vehicles[model]
    if not entry or entry.enabled == false then
        return nil
    end

    local camber = entry.camber or {}
    local suspensionType = entry.suspensionType or 'unknown'

    if suspensionType == 'straight_axle' and camber.enabled == nil then
        camber.enabled = false
    end

    -- Config semantics:
    --   minHeight = LOWEST ride height / aired-out stop
    --   maxHeight = HIGHEST ride height / aired-up stop
    -- GTA's suspension native is backwards numerically, so we normalize here.
    local configuredLowest = entry.minHeight
    if configuredLowest == nil then
        configuredLowest = Config.DefaultMin
    end

    local configuredHighest = entry.maxHeight
    if configuredHighest == nil then
        configuredHighest = Config.DefaultMax
    end

    local numericMin = math.min(configuredLowest, configuredHighest)
    local numericMax = math.max(configuredLowest, configuredHighest)
    local lowestHeight = math.max(configuredLowest, configuredHighest)
    local highestHeight = math.min(configuredLowest, configuredHighest)

    return {
        minHeight = numericMin,
        maxHeight = numericMax,
        lowestHeight = lowestHeight,
        highestHeight = highestHeight,
        step = entry.step or Config.DefaultStep,
        defaultHeight = entry.defaultHeight or Config.DefaultHeight,
        suspensionType = suspensionType,
        camber = {
            enabled = camber.enabled == true,
            min = camber.min or 0.0,
            max = camber.max or 0.0,
            default = camber.default or 0.0,
            tuckFactor = camber.tuckFactor or 0.0,
            frontOnly = camber.frontOnly == true,
            rearOnly = camber.rearOnly == true,
            invertSides = camber.invertSides == true
        }
    }
end

function Shared.BuildState(model, height, camber)
    return {
        model = tostring(model),
        height = Shared.Round(height or 0.0, 3),
        camber = Shared.Round(camber or 0.0, 3)
    }
end

function Shared.ComputeAutoCamber(cfg, height)
    if not cfg or not cfg.camber or not cfg.camber.enabled then
        return 0.0
    end

    local highestHeight = cfg.highestHeight or cfg.minHeight
    local lowestHeight = cfg.lowestHeight or cfg.maxHeight
    local range = lowestHeight - highestHeight
    if range == 0 then
        return cfg.camber.default or 0.0
    end

    local loweredRatio = (height - highestHeight) / range
    loweredRatio = Shared.Clamp(loweredRatio, 0.0, 1.0)

    local target = (cfg.camber.default or 0.0) + ((cfg.camber.tuckFactor or 0.0) * loweredRatio)
    return Shared.Clamp(target, cfg.camber.min, cfg.camber.max)
end

function Shared.DebugPrint(...)
    if Config.Debug then
        print('[pp_airride]', ...)
    end
end
