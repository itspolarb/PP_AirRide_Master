# PP AirRide v1.0.0

Standalone persistent air ride / ride height controller for FiveM.

PP AirRide gives supported vehicles synced, persistent ride-height control with optional visual camber. It is built to be easy to configure, simple to expand, and clean to migrate into a framework-backed setup later.

## Features

- Standalone resource
- Persistent saved state by vehicle plate using JSON
- Synced state for all players
- Commands, keybinds, and controller support
- Smooth raise/lower behavior with separate air-up and air-out rates
- Optional automatic camber per supported vehicle
- Per-vehicle configuration for ride height, rate feel, and camber behavior
- Quiet by default with no HUD or notification spam

## Included controls

### Commands
- `/airup`
- `/airdown`
- `/airreset`

### Default keybinds
- `Page Up` = air up / raise vehicle
- `Page Down` = air out / lower vehicle
- `Home` = reset to configured default ride height

### Default controller inputs
- D-pad Up = air up / raise vehicle
- D-pad Down = air out / lower vehicle
- D-pad Left = reset to configured default ride height

## Install

1. Drop `pp_airride` into your server's resources folder.
2. Add `ensure pp_airride` to `server.cfg`.
3. Restart the server or start the resource manually.
4. Configure supported vehicles in `pp_airride/config.lua`.

## Persistence

Saved state is stored in:

- `pp_airride/data/vehicles.json`

The current standalone release uses plate-based persistence. That makes it easy to test and deploy now, while leaving a clean upgrade path to framework-owned vehicle identifiers later.

## Configuration quick start

Supported vehicles live in `Config.Vehicles`.

Example:

```lua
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
}
```

### Height semantics

This resource normalizes GTA/FiveM's backward suspension-height native behavior.

Config values are interpreted like this:

- `minHeight` = lowest ride height / aired-out stop
- `maxHeight` = highest ride height / aired-up stop

That means you should configure the car by how it should sit, not by raw native sign logic.

### Suspension types

Supported values:

- `ifs`
- `irs`
- `straight_axle`

For most straight axle setups, leave camber disabled.

## Documentation

- `docs/CONFIGURATION.md` — full config reference
- `docs/INSTALLATION.md` — install/update steps
- `docs/TECHNICAL.md` — how the script works
- `CHANGELOG.md` — release notes

## Notes

- This release is intentionally quiet. HUD and screen notifications are disabled.
- Camber is a visual effect. Some vehicles will need per-model tuning.
- For vehicles that behave strangely with mirrored camber, use `camber.invertSides`.

## Planned upgrade path

PP AirRide was structured so it can later be adapted to framework-backed ownership and storage. The clean future swaps are:

- plate identifier -> framework vehicle identifier
- JSON persistence -> SQL/framework vehicle storage
- standalone commands -> framework menu/integration
