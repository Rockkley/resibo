# Reference art decomposition

This document records the reusable assets extracted or reconstructed from the supplied Rust & Roots reference and how the game consumes them.

## UI sprite atlas

`assets/reference_ui_atlas.svg` is a 6-column × 3-row atlas. Every cell is 200 × 200 pixels and is designed to be used as an independent `AtlasTexture`.

| Cell | Sprite ID | Runtime use |
|---:|---|---|
| 0 | coin | Coin counter |
| 1 | wood | Timber counter |
| 2 | gem | Premium currency counter |
| 3 | mail | Mail action |
| 4 | friends | Neighbour/social action |
| 5 | settings | Settings action |
| 6 | tasks | Quest rail |
| 7 | map | Map rail |
| 8 | trophy | Achievement rail |
| 9 | build | Construction navigation |
| 10 | inventory | Inventory navigation |
| 11 | recipes | Recipes navigation |
| 12 | market | Market navigation |
| 13 | profile | Profile navigation |
| 14 | camera_plus | Zoom in |
| 15 | camera_minus | Zoom out |
| 16 | camera_pan | Recenter camera |

## Seed and crop sprites

`assets/reference_seed_icons.svg` is a six-cell 120 × 128 atlas for carrot, tomato, cabbage, corn, pumpkin and beet. The seed picker uses these independent vegetable sprites. The growing plants in the world continue to use `assets/crops_growth.svg` and `assets/crops_extra.svg`, which contain the timed three-stage crop artwork.

## Existing world and character art

- `assets/farm_world.svg`: illustrated farm landscape used as the world base layer.
- `assets/farm_buildings.svg`: six independent production-building sprites for placed buildings.
- `assets/characters_atlas.svg`: animated farmer and animal frames.
- `assets/farmer_portrait.svg`: profile portrait.
- `assets/farm_ambient.gdshader`: foliage wind and water shimmer over the rendered farm canvas.

The world base remains a painted environment layer; interactive beds, placed production buildings, animated characters, waterwheel, well, smoke, firelight, particles and crop growth are rendered or updated independently by `scripts/farm_art.gd`. Fully separating every house, fence, tree cluster, flower bed and waterfall fragment into individual editor-managed nodes remains a separate art-production task; this version does not pretend that the background illustration itself has been completely sliced into hundreds of pieces.

## 0.16.0 — First world-object extraction

The eight oak instances are no longer baked into `farm_world.svg`. Their shared artwork is stored in `assets/tree_oak.svg`; each instance is positioned and animated independently by `_draw_decomposed_trees()` in `scripts/farm_art.gd`. Each instance has its own scale and sway phase. The background remains responsible for terrain, river, paths, architecture and decorative details not yet extracted.

Wooden fence segments were also extracted into `assets/fence_wood.svg`. Eight segments are placed independently by `_draw_decomposed_fences()`, retaining the original world coordinates and rotation. Both trees and fences are removed from the static SVG background.

## 0.17.0 — Independent environment props

- `assets/flower_white.svg`: reusable flowering plant sprite. Twelve instances retain the coordinates and relative sizes from the source illustration.
- `assets/grass_tuft.svg`: reusable grass clump sprite. Five instances retain their source positions and scales.
- `assets/lantern_wood.svg`: standalone wooden lantern sprite. Four instances preserve the original lamp positions; their warm light halos are rendered separately and flicker subtly.
- The flower, grass-tuft and lantern uses were removed from `assets/farm_world.svg`. The runtime draws these props in world coordinates, applying the active camera transform and zoom.

## 0.18.0 — Independent groundcover

- `assets/moss_clump.svg`: one reusable moss/low-undergrowth sprite used by 42 independently positioned instances. Each keeps its source scale and receives a small, independent wind phase.
- `assets/wildflower_pink.svg`, `assets/wildflower_gold.svg` and `assets/wildflower_lavender.svg`: three reusable variants for 26 small wildflowers distributed around the landscape.
- The source positions were removed from `assets/farm_world.svg`; the renderer applies the active camera transform, zoom and reduced-motion setting.

## 0.19.0 — Standalone stone bridge

- `assets/stone_bridge.svg`: the original lower-stream stone bridge, extracted as a 260 × 140 world sprite without changing its vector geometry or palette.
- `_draw_decomposed_bridge()` renders the bridge at its original world-space offset (1120, 690), after the base landscape and daylight layer.
- The bridge's original paths are removed from `assets/farm_world.svg`; the river and surrounding banks remain part of the base landscape.

## 0.19.1 — Bridge geometry correction

- Corrected `assets/stone_bridge.svg` to use the exact original four SVG path/group elements from the pre-extraction farm map, retaining their original world coordinates, fills, strokes and line widths.
- The sprite uses `viewBox="1120 690 260 160"`; the runtime destination rectangle is now 260 × 160, preventing the lower part of the original bridge from being clipped.

## 0.20.0 — Independent garden planters

- `assets/garden_planters.svg` contains the two original herb and flower planters from the lower garden lane as a 200 × 140 reusable world sprite. Their source vector geometry and shadow filter are preserved.
- `_draw_decomposed_planters()` renders the extracted artwork at its original world-space position (570, 690); the static background no longer contains either planter.

## 0.21.0 — Camera-aware render culling

Independent world props and placed farm objects now share a viewport visibility predicate in `scripts/farm_art.gd`. The predicate maps the visible control rectangle back into world coordinates and expands it by a conservative margin. Individual sprite passes keep their original world positions, transforms and animation phases; objects outside the expanded view are simply not submitted for drawing until the camera approaches them. Gameplay hit testing and save data are unchanged.

## 0.22.0 — Ambient render culling

Ambient effects and fixed landmarks now use the same world-space viewport predicate as extracted scenery and placed farm objects. Individual particles are tested using conservative bounds that include their visible size and motion. Fixed landmarks are skipped as complete groups when outside the expanded camera view. Animated characters use one conservative group bound. No simulation state, interaction signal, world coordinate, or animation phase is modified.
