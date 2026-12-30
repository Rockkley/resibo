# Changelog

## 0.14.0 — Reference farm update

- Reworked the bottom navigation to match the supplied reference: Build, Inventory, Recipes, Market and Profile.
- Open the seed catalog when entering a fresh farm, with the first six choices ordered as carrot, tomato, cabbage, corn, pumpkin and beet.
- Added cabbage and beet as fully playable crops with individual three-stage illustrations, growth times, seed costs, harvest values and XP.
- Added cabbage and beet pickling recipes to the preserving workshop.
- Added smooth cross-fades when crops change growth stages, subtle plant motion, moving water highlights and drifting petals.
- Updated farm panels and navigation to a warm wood-and-antique-gold palette while preserving the green primary planting action.
- Expanded integration tests to cover the fourteen crop illustrations and updated navigation.
- Android version: 0.14.0 (version code 16).

## 0.15.0 — Reference sprite integration

- Added a dedicated SVG icon atlas for resource counters, mail, neighbours, settings, quests, map, achievements, construction, inventory, recipes, market, profile and camera controls.
- Added six independent vegetable seed illustrations (carrot, tomato, cabbage, corn, pumpkin and beet).
- Replaced text glyphs in the main navigation and resource counters with atlas-backed sprites.
- Added a canvas shader for wind-driven foliage and flowing-water shimmer.
- Expanded interaction smoke tests to validate atlas dimensions, sprite regions and button-to-action wiring.
- Android version: 0.15.0 (version code 17).

## 0.16.0 — Independent world objects

- Extracted eight oak tree instances and eight wooden fence segments from the painted farm background into reusable standalone SVG sprites.
- Removed embedded tree and fence instances from the background illustration.
- Added eight independently rendered trees with individual phase offsets and subtle wind-driven sway, plus eight independently rendered fence segments with preserved rotations.
- Kept tree positioning in world coordinates and applied the active camera transform and zoom to every sprite.
- Added smoke checks for the extracted asset, all eight instances and the absence of baked-in tree placements.
- Android version: 0.16.0 (version code 18).

## 0.17.0 — Independent flora and lanterns

- Extracted twelve white flower props, five grass tufts and four wooden lanterns into standalone SVG resources.
- Removed their baked instances and unused source definitions from the static farm background.
- Added world-space instance data for independent placement and subtle per-instance wind sway.
- Added gentle animated light halos and flicker to the four lanterns after the daylight overlay.
- Extended smoke tests to verify all prop textures, instance counts and the absence of baked-in decorative placements.
- Android version: 0.17.0 (version code 19).

## 0.18.0 — Independent groundcover

- Extracted forty-two moss/undergrowth details from the painted landscape into a reusable sprite with independent world-space instances and subtle wind motion.
- Extracted twenty-six small pink, gold and lavender wildflowers into three reusable color variants.
- Removed all forty-two moss clumps and twenty-six flower placements from the background SVG.
- Extended smoke tests to validate all groundcover assets, instance counts and static-background removal.
- Android version: 0.18.0 (version code 20).

## 0.19.0 — Standalone stone bridge

- Extracted the stone bridge crossing the lower stream into `assets/stone_bridge.svg`.
- Preserved the original bridge geometry, color palette, world position and dimensions.
- Removed the bridge paths from the static farm background and added a dedicated world-sprite draw pass.
- Extended smoke coverage for the sprite dimensions, background cleanup and runtime renderer.
- Android version: 0.19.0 (version code 21).

## 0.19.1 — Bridge geometry correction

- Restored the bridge's exact original SVG path geometry, stroke widths and colors from the pre-extraction world map.
- Corrected the sprite viewport to 260 × 160 so the full lower edge and railing posts are retained.
- Updated the runtime destination rectangle and smoke-test dimensions.
- Android version: 0.19.1 (version code 22).

## 0.20.0 — Independent garden planters

- Extracted the two lower-lane herb and flower planters into `assets/garden_planters.svg`, preserving the original vector paths, colors, outline widths and shared shadow treatment.
- Removed the planter geometry from the static farm background and added a dedicated world-space draw pass at its original coordinates.
- Extended smoke tests to validate the extracted sprite, background cleanup and renderer wiring.
- Android version: 0.20.0 (version code 23).

## 0.21.0 — Viewport culling for world objects

- Added camera-aware visibility checks for extracted landscape props, groundcover, lanterns, garden structures, crop beds and production buildings.
- Objects are skipped only when their conservative world-space bounds are outside the camera viewport; edge margins account for sprite dimensions, rotation and ambient sway.
- Preserved source coordinates, scale, animation, draw order and all gameplay state.
- Added interaction smoke checks for visible/off-screen culling decisions and verifies that each independent world-object pass uses the culling helper.
- Android version: 0.21.0 (version code 24).

## 0.22.0 — Camera-aware ambience rendering

- Added viewport culling to ambient birds, pollen, fire embers, river highlights and drifting petals.
- Skipped off-screen windmill, waterwheel, well, orchard fruit, fire glow, smoke and decorative light draw calls.
- Added conservative bounds around animated farm characters so their atlas sprites are not submitted while the group is outside the camera view.
- Preserved particle positions, animation phases, draw order and all gameplay interactions.
- Extended smoke tests to verify camera-aware culling in every ambient render pass.
- Android version: 0.22.0 (version code 25).

## 0.23.0 — Resilient save recovery

- Load profile data from the backup file when the primary save is missing, unreadable or contains invalid JSON.
- Validate parsed save content before applying it to the active profile.
- Warn when recovery succeeds from the backup so a damaged primary file is not silently mistaken for a clean save.
- Add integration smoke tests for corrupted-primary and backup-only recovery paths.
- Android version: 0.23.0 (version code 26).

## 0.24.0 — Compact responsive HUD and camera framing

- Rebuilt the top HUD sizing so player identity, six stat chips and action buttons share a single horizontal row.
- Disabled word wrapping for compact resource labels; assigned explicit chip widths and moved each resource-shop plus button inside its matching resource chip.
- Reduced the oversized avatar and top action controls and tightened the header height.
- Refit the farm camera to the entire available world area and recalculate framing after viewport resizing.
- Added smoke checks for HUD height, horizontal counter space, single-line stat labels and complete world framing.
- Android version: 0.24.0 (version code 27).

## 0.25.0 — Responsive landscape HUD

- Added three adaptive HUD density profiles for wide, compact and narrow Android landscape screens.
- Scales the player identity block, avatar, resource chips, resource icons and quick-action buttons according to available viewport width.
- Keeps all six resource counters on a single horizontal line without pushing controls outside the header.
- Recalculates HUD sizing when the application viewport changes and restores the wide layout when space becomes available again.
- Added regression coverage for narrow (720 px) and wide (1280 px) viewport layouts.
- Android version: 0.25.0 (version code 28).

## 0.26.0 — Farm composition correction

The composition update is built on the same world coordinate system as the painted farm background.

- Corrected the six runtime garden-bed anchor points to match the exact coordinates painted into the static farm background; crop sprites, selection outlines and tap targets no longer drift 74 px below the beds.
- Moved the barn 200 px down into a separate lower-left clearing, eliminating its overlap with the farmhouse footprint.
- Relocated the nearby oak tree and updated its interaction hotspot and scenery blocker to match the revised composition.
- Added smoke checks that compare all six runtime bed anchors with the SVG background and verify the barn's separated transform.
- Android version: 0.26.0 (version code 29).

### 0.26.0 — Farm layout correction (follow-up)

- Moved all six fixed garden beds out of the windmill, farmhouse and workshop footprints into a spaced courtyard layout that also leaves clear tap zones for the farmer and animals.
- Matched the baked SVG bed positions to the interactive world-coordinate anchors.
- Tightened empty-bed hitboxes and aligned selection outlines to the visible bed geometry; planted crops retain a taller tap target.
- Prioritized the orchard tree and well hitboxes so garden-bed hit areas cannot swallow their taps.
- Added/updated smoke assertions for the relocated bed anchors and interactive orchard objects.
