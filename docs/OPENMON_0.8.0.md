# OpenMon 0.8.0 — Creatures Awakened

OpenMon 0.8.0 advances the third-person 3D foundation with individual creature silhouettes, a shared animation rig and a separate 3D battle arena.

## Species catalogue

All 16 original species have a distinct low-poly silhouette and palette: Mossbit, Pebblit, Breezlet, Ripplet, Cindercub, Thornling, Fernling, Flintmole, Cloudpup, Bogbud, Cragora, Elderbloom, Gloamroot, Lanternay, Mirehorn and Zephyroo.

The models are generated from lightweight primitive meshes in `godot/scripts/world/creature_model_factory.gd`. They are original in-game designs, not imported Blender/GLB assets. The same catalogue is used by overworld companions, wild encounters, previews and battle combatants.

The overworld received a light environmental detail pass with instanced grass and flowers, scattered stone clusters and small mushroom groups. These use MultiMesh where practical to keep draw-call and geometry costs controlled.

## Animation states

Every model has an AnimationPlayer rig with:

- `idle` — subtle breathing, head movement, tail sway and wing movement.
- `walk` — body bounce and alternating leg movement.
- `attack` — forward lunge and recoil.
- `hit` — impact reaction.
- `faint` — a controlled fall.

This is a reusable low-poly animation foundation, not a bespoke hand-keyed skeleton for every species.

## Dedicated 3D battle

Encounters now use a separate battle scene rendered in an isolated SubViewport. It owns its own World3D, arena, camera, environment, lights and persistent combatant models. Resolved battle actions are presented in sequence: attack animations complete before the opponent responds, fainted creatures play their fall animation, and hits/misses receive visual feedback. Repeated input is locked while a combat animation is resolving. Turn order, damage, capture, rewards, progression and saves remain in the existing domain layer.

## Compatibility and scope

- Existing version-3 saves remain compatible.
- Exploration, quests, items, evolution and team progression remain in place.
- GitHub Actions remains manual-only (`workflow_dispatch`); no push, pull-request or scheduled build was added.
- Online co-op is not implemented and remains deferred until the single-player 3D loop is stable.
- Imported authored creature assets, original music and sound effects remain future work.

## Validation

`test_openmon_080.gd` checks all 16 model entries, five animation states, shared overworld usage and battle-stage create/switch/clear behavior. The Godot editor import, complete runtime test suite and Windows/Linux exports still need to be executed through the manual Actions workflow.
