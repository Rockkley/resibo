# Rust & Roots

A story-driven Android farming game where a medieval frontier grows alongside forgotten machines.

## Foundation
- Godot 4 project with portrait mobile layout.
- Stylized pixel-art / low-poly farm diorama.
- Farmer profile, local autosave, planting, harvesting and selling.
- XP comes from sold crops; story chapters unlock through levels.
- GitHub Actions exports an Android APK on pushes, pull requests and manual runs.

## Build
Open in Godot 4.3. Install matching Android export templates and configure an Android SDK for local builds. CI uploads `RustAndRoots.apk` as the `rust-and-roots-android-debug` artifact. This is not a Google Play release.

Save data is stored in `user://savegame.json`.


## Isometric 2D edition

The farm is now a landscape isometric world with animated water, trees, a windmill, a farmer, a small automaton and crop sprites that change across three growth stages. Drag to pan; pinch or use the on-screen controls to zoom. Garden beds and all management systems open in contextual floating panels rather than switching full-screen tabs.

The current release includes twelve crops, five expandable land areas and six production chains. Save data remains local to the device and is migrated from earlier prototypes.
