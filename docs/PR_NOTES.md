# PR: FiveM script porting

Adds client-side modules adapted from the listed FiveM resources so they sit on top of the existing HOOD RP net and item systems.

- New parts under `hood_rp/parts/`:
  - `hacking_minigame.gd`
  - `security_guard.gd`
  - `medical_kit.gd`
  - `bank_heist.gd`
- `reference/original_fivem/` 
- README

## Not changed

- Core `main.gd`, patches, views, computer, existing medical / illegal_jobs / heist_doors logic.
- `mod.json` version and patches stay as-is.
- No new assets required to load; item icons can be added later under `assets/items/`.

## Notes

Full jobs and heists will be configured after the holidays, I'll reach out to ask about matching `hood_rp_server` modules
- Feature flags keep them off until the server enables them.*
- Adding more guides for how to use each of the following parts that I've added
- Added more optional ideas to the TODO.md

All credit for the original framework goes to Rekington.
