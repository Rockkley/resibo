# Rust & Roots

An original landscape isometric 2D farming and production game for Android, built with Godot 4.3.

## Controls
Drag the farm with one finger. Pinch with two fingers to zoom. The on-screen plus/minus/centre buttons provide an alternative. Tap a garden bed to open its contextual panel. Use the bottom toolbar for seeds, land, production, storage, market and profile management.

## Profiles and saves
Each farmer has an independent save. The last active profile opens automatically on the next launch; logging out returns to the profile selector. The game saves after meaningful actions and when the app is paused or closed. Crop and workshop timers use absolute timestamps, so they continue while the app is not running.

## Gameplay
Twelve crops, five land areas, constructible garden beds, six production buildings and three upgrade levels per building. Harvest raw crops or process them into higher-value products.

## Performance
The isometric environment is cached as a single detailed texture. Only the interactive crops and lightweight animated effects are refreshed; this avoids rebuilding hundreds of map tiles repeatedly.

## Build
GitHub Actions launches the scene, runs a profile/gameplay integration smoke test, exports and signs a debug APK, and uploads the artifact.
