# Rust & Roots — Design & technical notes

## Visual direction
Landscape Android farming sim. The game world is an original isometric 2D illustration with detailed timber buildings, stone paths, fields, a windmill, bakery, workshops, river, bridge, trees and warm lighting. The farm artwork is a single static texture; plants and a small set of effects are drawn above it as independent game elements. This keeps the image detailed without redrawing hundreds of terrain tiles every frame.

## Camera and rendering
The farm is a large isometric map. Drag with one finger to pan, pinch with two fingers to zoom, use mouse wheel in desktop builds, and use on-screen zoom/centre controls. The camera is clamped to world bounds. The background is cached as one imported texture; only crop sprites, selection highlights, windmill blades, steam and water glints are refreshed. Static world artwork is rendered as one cached texture. Crop, windmill and ambience animation layers update at 30 Hz; the engine frame rate is capped at 60 FPS to avoid uncontrolled rendering on mobile devices., while the game UI clock refreshes once per second.

## Profiles and saving
Every farmer has a separate file: `user://profile_<id>.json`. The profile index at `user://profiles.json` stores the profile list and the last active profile ID. On launch, the last active profile is resumed automatically. The profile selector appears on first launch or after the player explicitly logs out; it supports creating and switching between independent farms.

The game writes a small JSON save after every meaningful state change: planting, harvesting, building, unlocking land, production, collection, upgrade, selling, profile edits and relevant selections. It also saves when the app pauses, loses focus, resumes and closes. It deliberately does not rewrite the complete save every second. Writes go through a temporary file and retain a backup copy.

## Offline time
Crop and production deadlines are stored as absolute UNIX timestamps (`planted_at` and `ready_at`). Remaining time is calculated from the current system clock when the app opens or resumes. For example, if a five-minute crop has been growing for three minutes while the app was closed, it returns with two minutes remaining. No background process needs to run while the app is closed.

## Crop progression
Twelve crops unlock by level, from Turnips at level 1 to Crystalroot at level 15. Their durations range from two minutes to two hours. Crop art is drawn from a three-stage atlas; each crop transitions from sprout to young plant to mature produce.

## Estate expansion
The Homestead and four additional areas unlock at levels 3, 6, 9 and 13: Meadow, Old Orchard, Riverside and Highlands. Each area supports up to six garden beds. Players pay to unlock areas and then construct individual beds.

## Production
Six production chains:
- Windmill: 2 Wheat → Flour.
- Bakery: 2 Flour → Bread.
- Jam Kitchen: 2 Strawberries → Berry Jam.
- Oil Press: 3 Sunflowers → Sunflower Oil.
- Preserving House: 2 Tomatoes + 2 Corn → Vegetable Preserves.
- Arcane Still: 2 Moonberries → Moon Essence.

Buildings have three upgrade levels. Upgrades speed up processing; level 3 doubles collected output. Production deadlines keep running while the app is closed.

## Validation
CI performs a headless main-scene startup test, a profile and gameplay integration test, and then exports the Android APK. The integration test covers profile isolation, automatic resume, offline crop time, popups, zoom, harvest, storage, production and sales.
