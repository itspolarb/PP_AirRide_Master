# Technical Overview

## What the script does

PP AirRide stores a target ride height for each supported vehicle identifier and syncs that target to clients. Each client then eases the local vehicle toward the target instead of trying to network every tiny movement step.

## Persistence model

The standalone release uses:
- identifier: vehicle plate
- storage: `data/vehicles.json`

That keeps the release lightweight while preserving a clean future path to framework-backed persistence.

## Sync model

### Client
- reads driver input
- requests current saved state when entering a supported vehicle
- sends target state changes to the server
- eases local ride height and camber toward the target
- lightly reapplies streamed vehicle state to keep visuals consistent

### Server
- validates the incoming target state against the configured bounds
- computes the correct camber for the requested height
- saves the normalized state by plate
- broadcasts the updated state to clients

## Height normalization

GTA/FiveM suspension height values are numerically backward from how people expect to configure them. This release normalizes that inside shared config parsing so:

- configured `minHeight` is the lowest stop
- configured `maxHeight` is the highest stop

## Camber behavior

Camber is applied visually per wheel by side-aware wheel Y rotation. The saved camber value is computed from the current ride height and the configured `tuckFactor`, then mirrored left/right when applied.

Because vehicle models do not all behave identically, `invertSides` exists for per-model correction.
