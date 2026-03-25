Config = {}

Config.Debug = false

Config.PersistenceMode = 'json'
Config.IdentifierMode = 'plate'

Config.StreamReapplyIntervalMs = 900
Config.ControlTickMs = 0
Config.AnimationTickMs = 16
Config.HoldRepeatMs = 280
Config.HeightRaiseStep = 0.00055 -- raising the body / airing up
Config.HeightLowerStep = 0.00080 -- lowering the body / airing out
Config.CamberLerpStep = 0.0009

Config.DefaultStep = 0.01
Config.DefaultHeight = 0.0
Config.DefaultMin = 0.10 -- LOWEST ride height / aired-out stop
Config.DefaultMax = -0.08 -- HIGHEST ride height / aired-up stop

Config.AllowDriverOnly = true
Config.RequireEngineOn = false
Config.AllowWhileMoving = false
Config.MaxSpeedMphForAdjustment = 25.0

Config.Commands = {
    Up = 'airup',
    Down = 'airdown',
    Reset = 'airreset',
}

Config.Keybinds = {
    Up = 'PAGEUP',
    Down = 'PAGEDOWN',
    Reset = 'HOME'
}

Config.Controller = {
    Enabled = true,
    Up = 172,    -- INPUT_CELLPHONE_UP / D-pad Up
    Down = 173,  -- INPUT_CELLPHONE_DOWN / D-pad Down
    Reset = 174  -- INPUT_CELLPHONE_LEFT / D-pad Left
}

Config.Notify = function(message)
    -- Intentionally quiet for now to avoid UI spam while testing.
end

-- Notes:
--  minHeight = LOWEST ride height / aired-out stop
--  maxHeight = HIGHEST ride height / aired-up stop
--  GTA/FiveM suspension values are backwards numerically, so positive tends to go lower and negative tends to go higher.
--  The script normalizes that for you now, so config these semantically.
--  suspensionType = 'ifs' or 'irs' or 'straight_axle'
--  camber.enabled should generally stay false for straight axles
--  wheel indexes usually map as:
--    0 = front left
--    1 = front right
--    2 = rear left
--    3 = rear right
Config.Vehicles = {
    [`sultanrs`] = {
        enabled = true,
        suspensionType = 'irs',
        minHeight = 0.067,
        maxHeight = -0.02,
        step = 0.01,
        defaultHeight = 0.02,
        camber = {
            enabled = true,
            min = -0.023,
            max = 0.0,
            default = 0.0,
            tuckFactor = -0.023,
            frontOnly = false,
            rearOnly = false,
            invertSides = false
        }
    },

    [`jester4`] = {
        enabled = true,
        suspensionType = 'ifs',
        minHeight = 0.085,
        maxHeight = -0.02,
        step = 0.01,
        defaultHeight = 0.02,
        camber = {
            enabled = true,
            min = -0.02,
            max = 0.0,
            default = 0.0,
            tuckFactor = -0.02,
            frontOnly = false,
            rearOnly = false,
            invertSides = false
        }
    },

    [`comet6`] = {
        enabled = true,
        suspensionType = 'irs',
        minHeight = 0.08,
        maxHeight = -0.06,
        step = 0.01,
        defaultHeight = 0.02,
        camber = {
            enabled = true,
            min = -0.015,
            max = 0.0,
            default = 0.0,
            tuckFactor = -0.015,
            frontOnly = false,
            rearOnly = false,
            invertSides = false
        }
    },		
}
