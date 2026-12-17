# Rust & Roots

An original isometric 2D farming and production game for Android, built with Godot 4.3.

## Controls
Drag the farm with one finger. Pinch with two fingers to zoom. On-screen plus/minus/centre controls provide an alternative. Tap an empty garden bed to choose seeds; tap a crop to inspect growth or harvest it; tap a workshop to choose one of its recipes.

## Land and construction
Unlock estate parcels with land points earned through levelling up. Buy garden beds and workshops with coins earned by selling crops and products. During placement, tap a highlighted free tile to choose the exact position. Occupied and adjacent tiles are blocked to prevent overlapping objects.

## Production
Each workshop has its own recipe list and can make multiple different products. Choose a recipe by tapping a built workshop, supply its ingredients, wait for production to finish, collect the product and sell it.

## Profiles and saves
Each farmer has an independent save. The last active profile opens automatically on launch; logging out returns to profile selection. The game saves after meaningful actions and when the app is paused or closed. Crop and workshop timers use absolute timestamps, so they continue while the app is not running.

## Performance
The static illustrated world is cached as a texture. Crops and buildings are separate sprites drawn in depth order; ambient animation updates at 30 Hz, with a 60 FPS engine cap.

## Build
GitHub Actions starts the scene, runs profile and gameplay integration tests, exports and signs the Android debug APK, then uploads it as an artifact.
