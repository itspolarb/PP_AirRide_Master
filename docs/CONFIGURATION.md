# Configuration Reference

## Global settings

### Persistence and identity
- `Config.PersistenceMode` — current release uses `json`
- `Config.IdentifierMode` — current release uses `plate`

### Timing and smoothing
- `Config.StreamReapplyIntervalMs` — how often streamed vehicles are lightly re-applied
- `Config.ControlTickMs` — input loop tick
- `Config.AnimationTickMs` — smoothing loop tick
- `Config.HoldRepeatMs` — repeat timing while holding raise/lower input
- `Config.HeightRaiseStep` — air-up smoothing rate
- `Config.HeightLowerStep` — air-out smoothing rate
- `Config.CamberLerpStep` — camber smoothing rate

### Restrictions
- `Config.AllowDriverOnly`
- `Config.RequireEngineOn`
- `Config.AllowWhileMoving`
- `Config.MaxSpeedMphForAdjustment`

### Input config
- `Config.Commands`
- `Config.Keybinds`
- `Config.Controller`

## Vehicle entries

Each supported vehicle is defined in `Config.Vehicles` by model hash key.

### Core fields
- `enabled` — whether the vehicle is supported
- `suspensionType` — `ifs`, `irs`, or `straight_axle`
- `minHeight` — lowest ride height / aired-out stop
- `maxHeight` — highest ride height / aired-up stop
- `step` — per-press height amount
- `defaultHeight` — reset/default ride height

## Camber block

### Fields
- `enabled` — enables visual camber adjustment
- `min` — lowest allowed camber value
- `max` — highest allowed camber value
- `default` — default camber value
- `tuckFactor` — how much inward tuck is added as the vehicle lowers
- `frontOnly` — camber only front wheels
- `rearOnly` — camber only rear wheels
- `invertSides` — flips left/right wheel sign mapping for odd models

## Tuning advice

### Good starting point for most cars
- small height ranges first
- tiny negative camber only if needed for fitment
- keep `tuckFactor` subtle
- disable camber on straight axle vehicles

### If a car looks backwards on camber
Flip:

```lua
invertSides = true
```

### If the car spawns already slammed
That is usually saved state being restored from `data/vehicles.json` for the same plate.
