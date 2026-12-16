# Game design — Rust & Roots

## Format and art direction
Landscape Android game built as an isometric 2D farm. The camera looks down over a large diamond-grid estate with layered grass, paths, fences, rivers, trees and small medieval workshops. The visual style uses warm hand-painted colours, chunky silhouettes, soft shadows and brass details. Crop artwork is arranged as a sprite atlas with three growth stages and four visual archetypes, so planted beds visibly evolve before harvest.

## Camera and interaction
The farm is a large scrollable world. Drag with one finger to pan, pinch with two fingers to zoom, use the mouse wheel on desktop, and use the on-screen plus/minus/centre controls. Selecting a garden bed opens a floating contextual panel. The bottom action bar opens compact overlays for seeds, land, production, storage, market and farmer profile; the world remains visible behind each panel.

## Core loop
Plant seeds → wait for crops to mature → harvest into storage → sell raw crops or feed them into production buildings → collect finished goods → sell for a higher return → earn XP and coins → unlock more crops, land and buildings.

## Crop progression
Twelve crops unlock by level, from Turnips at level 1 to Crystalroot at level 15. Growth durations range from two minutes to two hours. Each crop is rendered as a seedling, a growing plant and a mature crop. Growth uses persistent timestamps, so it continues while the game is closed.

## Estate expansion
The Homestead begins with four beds. Four additional areas unlock at levels 3, 6, 9 and 13: Meadow, Old Orchard, Riverside and Highlands. Each area supports up to six garden beds. Players unlock each area and then pay to construct individual beds.

## Production chain
Six production buildings unlock gradually:
- Windmill: 2 Wheat → Flour.
- Bakery: 2 Flour → Bread.
- Jam Kitchen: 2 Strawberries → Berry Jam.
- Oil Press: 3 Sunflowers → Sunflower Oil.
- Preserving House: 2 Tomatoes + 2 Corn → Vegetable Preserves.
- Arcane Still: 2 Moonberries → Moon Essence.

Each building processes one batch at a time. Production continues while the game is closed. Buildings have three levels: upgrades reduce production time, and level 3 doubles collected output.

## Economy and progression
Selling crops or finished goods awards coins and XP. Raw crops can be sold directly; processed goods have higher sale values but require ingredients, a building and production time.

## Persistence
Profile name, currencies, level progress, selected crop and bed, crops growing in the fields, harvested inventory, constructed buildings, building levels and active production timers persist in `user://savegame.json`. The loader migrates earlier prototype saves by assigning beds to the Homestead and backfilling crop planting times.
