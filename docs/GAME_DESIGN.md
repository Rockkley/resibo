# Rust & Roots — Design & technical notes

## Visual direction
Landscape Android farming sim with a clean, original isometric world background and separate object sprites. The background contains terrain, river, paths, fences, rocks and trees only. Garden beds and workshops are drawn as independent objects positioned on the construction grid, so no baked-in buildings or empty plots overlap the player's placements.

## World and placement
The world uses five estate parcels arranged on an isometric grid: Homestead, Old Orchard, Meadow, Riverside and Highlands. New parcels unlock with estate points earned through level progression. Garden beds and production buildings are purchased with coins and must be placed manually on a highlighted free tile. Occupied cells and their immediate neighbours are blocked to maintain clear spacing. Cell coordinates are stored in each profile's save.

## Contextual interface
Tapping an empty garden bed opens an animated seed picker. Choosing a seed plants it immediately if the player can afford it. Tapping a growing crop opens a progress card; a mature crop can be harvested from the same card. Tapping a built workshop opens a recipe menu containing only that workshop's supported products. The action bar opens compact overlays for Build, Land, Storage, Market and Workshops; no full-screen tab switching is used.

## Crop progression and offline time
Twelve crops unlock by level. Their durations range from two minutes to two hours. Crops have three visual growth stages. Each planted plot stores absolute `planted_at` and `ready_at` UNIX timestamps, so time continues while the app is closed.

## Production
Six workshops have distinct recipe lists. The mill can grind Wheat into Flour, mill Corn into Cornmeal, or turn Potatoes into Starch. Other workshops similarly offer multiple recipes with different ingredients, durations and sale values. A player taps a built workshop, chooses a recipe, starts production, then collects and sells the finished item. Buildings can be upgraded to speed up production; level 3 doubles the collected output.

## Profiles and saving
Every farmer has a separate `user://profile_<id>.json` save. `user://profiles.json` stores the profile index and the last active profile. The last active profile is restored on launch unless the player explicitly logs out. The game saves after meaningful progress changes, and when the app pauses, loses focus or closes. Files are written through a temporary file and retain a backup.

## Performance
The static landscape is imported once as a texture. Interactive plots and workshops are drawn in depth order as separate sprites. Ambient effects and crop sway update at 30 Hz; the engine is capped at 60 FPS to avoid unnecessary rendering on mobile.

## Validation
CI starts the main scene, then tests profile isolation and resume, explicit logout, offline growth, popups, camera, land-point unlocking, manual tile placement, crop harvest, workshop placement, multiple per-building recipes, production, storage and sales before exporting Android.
