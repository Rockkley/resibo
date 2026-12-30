# Rust & Roots — Design & technical notes

## Visual direction
Version 0.14.0 adds the reference seed picker, two new crop species and additional ambient motion. The landscape farm, six separate production-building sprites, fourteen individually illustrated crop species with three growth stages, and four-row/four-frame character atlas are loaded as local resources inside the APK. The interface panels use Russian labels and the reference green-and-antique-gold palette. Landscape Android farming sim. The farm uses an original illustrated isometric landscape, separate six-building sprite atlas, twelve individually mapped crop illustrations with three growth stages, an illustrated farmer portrait and a 4×4 character animation atlas for the farmer, dog, cow and hens. Crop sprites include the raised bed itself—wooden frame, soil, side walls, bolts and plant—so the plant's base remains grounded. Three growth stages are selected from absolute crop timestamps.

## Camera and placement
A wide isometric farm map is panned by drag and zoomed by pinch or on-screen controls. The estate is divided into parcels on an isometric construction grid. Open a parcel with land points earned from levelling up. Beds and workshops are paid for with coins and placed manually on highlighted empty cells. Occupied cells and adjacent cells are blocked to prevent overlap. Object sprites are sorted by ground depth.

## Contextual interface
The farm opens with the selected bed's detail panel visible at the right, while the isometric world remains on the left. Tapping any bed opens its own context panel. An empty bed shows the currently selected crop, growth time, XP, sale value and seed cost, with separate actions to plant or open the seed catalog. Selecting a crop in the catalog does not plant it; planting requires a separate confirmation. The bottom navigation mirrors the reference: Build, Inventory, Recipes, Market and Profile. Seeds are opened from a selected empty bed; the left rail contains Quests, Map and Achievements. The forest-green panels and antique-gold borders follow the reference palette. Tapping a growing bed shows progress; a mature bed offers harvest. Tapping a workshop shows only its own recipes. The top HUD uses separate resource chips; the lower action bar opens compact overlays for Build, Land, Storage, Market and Workshops.

## Crop progression and offline time
Twelve crops unlock by level, from Turnips at level 1 to Crystalroot at level 15. Every crop has its own three-stage illustration in the 12×3 base atlas plus a 2×3 extension atlas. The bed panel and seed picker display the crop's own mature artwork; planted beds switch between seedling, growing and mature sprites as their absolute timer advances. The bed panel also shows a live progress bar and changes its action to harvest when ready. Growth ranges from two minutes to two hours. The planted_at and ready_at UNIX timestamps ensure that crops continue growing while the game is closed.

## Production
Six production buildings have their own multi-recipe lists. The player buys a workshop with coins, chooses a free tile, taps the placed building and selects a recipe. Ingredients are consumed when production starts; finished goods are collected into storage and sold at the market. Workshops can be upgraded to increase production speed and level-3 output.

## Profiles and saving
Each farmer has an independent JSON save file. The last active profile loads automatically unless the player logs out. Saves happen after state-changing actions and on app pause, focus loss and exit. Writes are atomic with a backup copy. Production and crop deadlines use absolute time.

## Interactive landmarks and animation
The farmhouse opens the player profile; the barn opens storage; the windmill opens mill recipes; the bakery and arcane still open their own production menus. The orchard tree can be harvested on a cooldown. The dog can be petted or fed, the cow yields milk, and the hens yield eggs. The well has a limited water supply and shortens the selected crop timer; the waterwheel irrigates all growing beds on a longer cooldown. The waterwheel has a dedicated tap target separate from the nearby workshop.

The farm illustration is a single cached landscape layer. Interactive beds and workshops are drawn from saved game state above it. The orchard fruit and stone well are layered as visible objects rather than invisible UI actions. Farmer, terrier, cow and hens now use a dedicated four-row, four-frame character atlas; the frame cycles animate clothing pose, dog tail and tongue, cow head/eyes and chicken pecking. Windmill blades and the waterwheel rotate, well water ripples, lanterns and bakery firelight flicker, smoke drifts from the chimney, and pollen floats through the scene. Crop growth stages update from absolute timestamps. Ambient layers update at 30 Hz; the engine is capped at 60 FPS. The reduced-animation setting does not hide interactive landmarks.

## Validation
CI starts the main scene and tests profile isolation/resume, explicit logout, offline crop time, popup windows, zoom, land-point unlocking, manual bed/building placement, seed preview/confirmation, crop harvest, multiple recipes per workshop, production, storage and sales. It also loads the character atlas and verifies that its idle animation advances through four frames. It also verifies that the orchard tree, stone well and waterwheel receive taps at their visible world positions before exporting Android.


## 0.15.0 reference sprite pass

The HUD uses individual SVG icon sprites for resource counters, mail, neighbours, settings, quests, map, achievements, construction, inventory, recipes, market, profile and camera controls. The seed picker uses six independently illustrated vegetable sprites from a dedicated atlas. The farm canvas applies a foliage/water shader so the landscape has continuous ambient movement in addition to the individual timed crop stages and animated world objects.


## Save recovery — 0.23.0

Profile loading now tries the primary JSON save and then its backup copy (.bak). A backup is used when the primary file cannot be opened, parses to invalid JSON, or does not contain a valid dictionary. The loader also checks for a backup when the primary file is missing. Automated integration coverage exercises both a corrupted primary file and a missing primary file while preserving the last valid profile state.

## UI layout and camera framing — 0.24.0

The top HUD now uses explicit single-line resource labels and minimum chip widths, with its resource-shop actions nested inside the matching resource chip. Player identity and actions occupy fixed-width regions while the stat row receives the remaining horizontal space. The farm canvas recalculates its camera fit whenever its viewport changes and uses a fit-to-world scale so the complete illustrated estate remains visible. Regression tests validate the HUD bounds and camera fit.
