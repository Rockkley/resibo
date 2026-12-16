# Game design — Rust & Roots

## Format and visual direction
Landscape mobile game in 2D. The farm is shown as a hand-painted top-down map with interactive garden beds, small buildings, paths, fences and clear crop silhouettes. No 3D viewport or 3D assets are used. Target design canvas: 1280×720.

## Core loop
Plant seeds → wait for crops to mature → harvest into storage → sell raw crops or feed them into production buildings → collect finished goods → sell for a higher return → earn XP and coins → unlock more crops, land and buildings.

## Crop progression
Twelve crops unlock by level, from Turnips at level 1 to Crystalroot at level 15. Growth durations range from two minutes to two hours. Seed costs and sale values rise with crop level. Crops are planted into individual constructed beds.

## Estate expansion
The Homestead begins with four beds and room for six. Four further areas unlock at levels 3, 6, 9 and 13: Meadow, Old Orchard, Riverside and Highlands. Each area has six possible garden beds. The player first unlocks the area, then pays to construct beds one by one.

## Production chain
Six production buildings unlock gradually:
- Windmill: 2 Wheat → Flour.
- Bakery: 2 Flour → Bread.
- Jam Kitchen: 2 Strawberries → Berry Jam.
- Oil Press: 3 Sunflowers → Sunflower Oil.
- Preserving House: 2 Tomatoes + 2 Corn → Vegetable Preserves.
- Arcane Still: 2 Moonberries → Moon Essence.

Each building processes one batch at a time. Production continues while the game is closed. Buildings have three levels: upgrades reduce production time, and level 3 doubles the collected output.

## Economy and progression
Selling crops or finished goods awards coins and XP. XP thresholds increase with each level. Raw crops can be sold directly; processed goods have higher sale values but require ingredients, a building and production time.

## Persistence
Profile name, currencies, level progress, selected crop and bed, crops growing in the fields, harvested inventory, constructed buildings, building levels and active production timers persist in `user://savegame.json`. The loader migrates the earlier prototype's save format by assigning existing beds to the Homestead.
