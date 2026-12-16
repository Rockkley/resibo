# Game design — Rust & Roots

## Premise
You inherit an abandoned farm on the edge of a medieval valley. Beneath it lies a network of ancient royal machines. Each successful harvest restores the settlement and powers a fragment of the machine kingdom.

## Visual direction
A warm pixel-art and low-poly hybrid: isometric field beds, painted pixel textures, chunky silhouettes, saturated greens, amber highlights and brass machinery with cyan energy. The initial prototype draws a colorful farm diorama in code; production-quality 3D assets and texture atlases remain a separate art-production milestone.

## Core loop
Choose a crop → plant → wait → harvest → sell → earn coins and XP → unlock story chapters and new systems.

## Crops
Turnip (cheap/fast), Carrot (medium), Moonberry (slow/high value). Every coin earned from sold produce also grants one XP. Each level requires 100 XP.

## Narrative milestones
Level 1: The Quiet Plot. Level 2: A Gear in the Soil. Level 3: The Sleeping Warden. Level 4: Water for the Valley.

## Persistence
Local profile, currencies, XP, selected crop and plot timers persist in `user://savegame.json`.
