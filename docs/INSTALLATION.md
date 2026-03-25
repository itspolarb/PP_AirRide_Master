# Installation

## Fresh install

1. Place the `pp_airride` folder in your server's resources directory.
2. Add `ensure pp_airride` to `server.cfg`.
3. Start the server.
4. Open `pp_airride/config.lua` and add or tune your supported vehicles.

## Updating from a test build

1. Stop the resource.
2. Back up your existing `config.lua` and `data/vehicles.json`.
3. Replace the resource with the new release files.
4. Re-apply any custom vehicle entries or tuning changes.
5. Start the resource again.

## Important persistence note

This release saves ride-height state by plate in `data/vehicles.json`.

If a vehicle respawns with the same plate, it will restore the last saved ride height and camber state for that plate.

If you want a car to come back to stock:
- use `/airreset` before storing/despawning it, or
- remove that plate entry from `data/vehicles.json`
