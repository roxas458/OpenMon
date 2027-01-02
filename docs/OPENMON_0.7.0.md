# OpenMon 0.7.0 — Into 3D

OpenMon 0.7.0 replaces the original 2D exploration scene with a third-person 3D game foundation while preserving its existing progression systems and saves.

## 3D world

- Replaced the main scene root with Node3D and the player with CharacterBody3D.
- Added a third-person Camera3D that can orbit while the right mouse button is held.
- Generated three connected low-poly environments: Grove Edge, Fernwood Trail and Moonfen Marsh.
- Added ground, paths, trees, water pools, reeds, boardwalks, the field station, Yara's refuge, beacons and a causeway arch.
- Added floor collision and camera-relative movement.

## 3D characters and creatures

- Rebuilt the explorer from 3D meshes, with a walk cycle and field outfit.
- Added a visible 3D companion that follows the player.
- Added 3D wild-creature models to encounters.
- Replaced the flat creature windows with animated 3D SubViewport previews.

## Preserved gameplay

Battle calculations, recruitment, evolution, quests, inventory, regions and NPC interactions continue to use their existing domain services. Moonfen remains locked behind the three beacons and Nara's evolution assignment.

## Save compatibility

The game still writes save version 3. Old 2D map positions are converted into the compact 3D metre scale during loading and converted back while saving, so existing profiles remain readable.

## Validation

The manual-only GitHub Actions workflow now runs a 3D scene and world smoke test before exporting Windows x64 and Linux x64. No automatic push or pull-request builds are configured.

This is the first 3D technical release. Character and creature meshes are still procedural low-poly prototypes; species-specific authored models, rigged animations, 3D battle staging, audio and online co-op remain future work.