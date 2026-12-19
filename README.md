# Rust & Roots

An original isometric 2D farming and production game for Android, built with Godot 4.3.

## Farm controls
Drag to pan and pinch to zoom. Tap an empty bed to open the illustrated crop picker. Selecting a seed previews its price and growing time; planting happens only after pressing the confirmation button. Tap growing crops for their timer and mature crops to harvest. Tap a placed workshop to choose from its own recipe list.

## Land and construction
Unlock additional parcels with land points earned by levelling up. Buy beds and production buildings using coins earned from sales. Choose the placement tile manually from highlighted free cells. The game blocks occupied and adjacent cells to prevent objects overlapping.

## Profiles and saves
Every farmer has an independent save. The last active profile resumes automatically unless the player explicitly logs out. Progress saves after meaningful actions and when the app pauses or closes. Crop and workshop timers continue while the game is not running.

## Production
Six workshops offer different recipes. Start a recipe with the required ingredients, wait for processing, collect the finished product and sell it. Buildings can be upgraded to improve production.

## Interactive world
The farmhouse opens the profile, the barn opens storage, and the windmill, bakery and arcane workshop each open their own production recipes. The orchard tree produces apples; the dog can be cared for; the cow produces milk; the chickens lay eggs. The well waters one selected crop and the waterwheel accelerates every growing bed. These landmarks have real hitboxes and gameplay effects.

## Visuals and performance
The farm is a landscape isometric world with illustrated buildings, raised beds, trees, river, waterfall, paths and fences. Crop sprites change through three growth stages. The windmill and waterwheel rotate; the well water ripples; bakery firelight and lanterns flicker; chimney smoke and pollen drift; the farmer and animals have idle animations. The UI follows the reference layout: profile and resources at the top, tasks/map/achievements at the left, contextual popups on the right and construction/inventory/recipes/market/profile at the bottom.

## Build
GitHub Actions starts the scene, runs profile and gameplay integration tests, exports and signs the Android APK, and uploads the artifact.
