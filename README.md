# Rust & Roots

An original isometric 2D farming and production game for Android, built with Godot 4.3.

## Farm controls
Drag to pan and pinch to zoom. The selected bed opens a contextual panel on the right. Empty beds show the selected seed, growing time, XP, sale value and seed price, plus separate actions to plant or open the crop catalog. Choosing a seed only changes the preview; planting requires a separate confirmation. Each of the fourteen crops has its own artwork and three visible growth stages, including cabbage and beet. The selected bed panel shows a large crop preview and live progress meter; the image changes as the crop grows, and the action switches to harvest when mature. Growing beds show their timer, and every placed workshop opens its own recipe list. The reference navigation provides Build, Inventory, Recipes, Market and Profile, each using its own reference-style illustrated icon; seeds open from a selected bed and land remains on the left map rail.

## Land and construction
Unlock additional parcels with land points earned by levelling up. Buy beds and production buildings using coins earned from sales. Choose the placement tile manually from highlighted free cells. The game blocks occupied and adjacent cells to prevent objects overlapping.

The farm lighting changes with local time of day, with dusk, night, dawn, lantern glow and bakery embers. Rex can be petted or fed, the cow produces milk and the hens lay eggs.\n\n## Profiles and saves
Every farmer has an independent save. The last active profile resumes automatically unless the player explicitly logs out. Progress saves after meaningful actions and when the app pauses or closes. Crop and workshop timers continue while the game is not running.

## Production
Six workshops offer different recipes. Start a recipe with the required ingredients, wait for processing, collect the finished product and sell it. Buildings can be upgraded to improve production.

## Interactive world
The farmhouse opens the profile, the barn opens storage, and the windmill, bakery and arcane workshop each open their own production recipes. The orchard tree produces apples; the dog can be cared for; the cow produces milk; the chickens lay eggs. The well waters one selected crop and the waterwheel accelerates every growing bed. These landmarks have real hitboxes and gameplay effects.

## Visuals and performance
The farm is a landscape isometric world with illustrated buildings, raised beds, trees, river, waterfall, paths and fences. Crop sprites change through three growth stages. The windmill and waterwheel rotate; the well water ripples; bakery firelight and lanterns flicker; chimney smoke and pollen drift. The farmer, terrier, cow and hens use their own four-frame illustrated idle animation cycles. The profile panel has an illustrated farmer portrait, and all fourteen crops display unique art in the seed picker. The UI follows the reference layout: profile and resources at the top, tasks/map/achievements at the left, contextual popups on the right and construction/inventory/recipes/market/profile at the bottom.

## Build
GitHub Actions starts the scene, runs profile and gameplay integration tests, exports and signs the Android APK, and uploads the artifact.


## Reference art integration — 0.15.0

- Separate SVG sprite atlases provide individual resource, navigation, construction, inventory, recipe, market, profile and camera icons.
- The six reference vegetables have dedicated illustrated seed sprites; growth remains driven by the existing three-stage crop atlases.
- A foliage/water shader adds subtle movement to the rendered farm scene while crop stage transitions and interactive systems continue to run independently.

## UI and viewport layout — 0.24.0

The top player HUD keeps the profile, level, XP and resource counters in a compact horizontal layout. Resource labels stay on one line and their shop shortcuts remain attached to their corresponding resource chips. The farm camera fits the full estate to the available game viewport and recenters after screen-size changes.

Current Android build: **0.25.0** (version code 28), with responsive HUD sizing for narrow and wide landscape screens.

Current Android build: **0.26.0** (version code 29).


Farm layout update: build **0.26.0** moves the six starting garden beds into the open courtyard, synchronizes the baked illustration with their interaction coordinates, and protects the tap targets of the orchard tree, well and moving farm animals.
