# Changelog

## v1.0.0

Initial public release.

### Added
- Standalone persistent air ride resource
- Plate-based JSON state saving
- Synced ride-height state for all players
- Commands, keybinds, and controller input support
- Separate smoothing behavior for air-up and air-out feel
- Optional visual auto-camber by supported vehicle
- Per-vehicle config with suspension type and camber options
- Quiet default behavior with no HUD or notification spam

### Notes
- Height config semantics are normalized so the config reads like a person expects, even though GTA's suspension native behaves backwards numerically.
- Camber is intentionally handled as a visual tuning aid and may need per-vehicle adjustment.
