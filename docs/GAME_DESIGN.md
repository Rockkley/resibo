# Rust & Roots — Design & technical notes

## Visual direction
Landscape Android farming sim. The farm uses an original illustrated isometric landscape, separate six-building sprite atlas, and twelve crop-growth frames. Crop sprites include the raised bed itself—wooden frame, soil, side walls, bolts and plant—so the plant's base remains grounded. Three growth stages are selected from absolute crop timestamps.

## Camera and placement
A wide isometric farm map is panned by drag and zoomed by pinch or on-screen controls. The estate is divided into parcels on an isometric construction grid. Open a parcel with land points earned from levelling up. Beds and workshops are paid for with coins and placed manually on highlighted empty cells. Occupied cells and adjacent cells are blocked to prevent overlap. Object sprites are sorted by ground depth.

## Contextual interface
Tapping an empty bed opens an animated seed picker. Twelve crop cards show an illustrated crop preview, growth time, seed price and unlock level. Selecting a card only previews it; planting requires a separate confirmation button. Tapping a growing bed shows progress; a mature bed offers harvest. Tapping a workshop shows only its own recipes. The top HUD uses separate resource chips; the lower action bar opens compact overlays for Build, Land, Storage, Market and Workshops.

## Crop progression and offline time
Twelve crops unlock by level, from Turnips at level 1 to Crystalroot at level 15. Growth ranges from two minutes to two hours. The planted_at and ready_at UNIX timestamps ensure that crops continue growing while the game is closed.

## Production
Six production buildings have their own multi-recipe lists. The player buys a workshop with coins, chooses a free tile, taps the placed building and selects a recipe. Ingredients are consumed when production starts; finished goods are collected into storage and sold at the market. Workshops can be upgraded to increase production speed and level-3 output.

## Profiles and saving
Each farmer has an independent JSON save file. The last active profile loads automatically unless the player logs out. Saves happen after state-changing actions and on app pause, focus loss and exit. Writes are atomic with a backup copy. Production and crop deadlines use absolute time.

## Animation and performance
The static landscape is a single texture. Interactive beds and buildings are drawn separately. Windmill blades rotate independently, water glints move, steam drifts from active production buildings and crop stages change with time. Ambient layers update at 30 Hz; the engine is capped at 60 FPS.

## Validation
CI starts the main scene and tests profile isolation/resume, explicit logout, offline crop time, popup windows, zoom, land-point unlocking, manual bed/building placement, seed preview/confirmation, crop harvest, multiple recipes per workshop, production, storage and sales before exporting Android.
