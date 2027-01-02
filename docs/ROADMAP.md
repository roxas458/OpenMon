# Roadmap

This roadmap is ordered by technical risk. Milestones are goals, not delivery-date commitments.

## Phase 0 — Foundation

- [x] Create repository and establish project identity.
- [x] Define Godot-first / Rust-later engine strategy.
- [x] Document engine-portability constraints.
- [x] Define initial data and multiplayer boundaries.
- [x] Add a minimal Godot project and boot scene.
- [x] Add example original creature and move data.
- [x] Add a deterministic battle damage prototype and headless test script.
- [ ] Run the project and test script in a local Godot 4 editor/runtime.

## Phase 1 — Local vertical slice

- [x] Player movement, camera bounds, and two connected woodland/clearing regions.
- [x] Data loader for creature and move definitions.
- [x] Weighted random creature encounters.
- [x] Initial turn-based battle state machine, turn order, and action resolution.
- [x] Basic battle UI and readable action feedback.
- [x] Local creature collection and six-creature party management.
- [x] Versioned local save/load with profile and party data.
- [x] Data-driven quest chain, NPC interaction, and Field Journal.
- [x] Item inventory, restorative tonics, and bonding items.
- [x] Expanded original creature roster and level-up move learning.
- [x] Elemental affinity and advantage rules with deterministic tests.
- [x] Legacy v1 save compatibility after the v0.2 profile expansion.

## Phase 2 — Co-op foundations

The v0.2.0 release remains a local single-player build. Lobby creation and synchronized presence are future work; quest and inventory data are structured as portable player-owned state.

- [ ] Lobby creation and joining.
- [ ] Player presence and ready state.
- [ ] Host-authoritative shared world state.
- [ ] Disconnect, reconnect, timeout, and resync handling.
- [ ] Network test harness with simulated latency and packet loss.

## Phase 3 — Shared gameplay

- [ ] Cooperative encounter flow.
- [ ] Multiplayer battle command validation.
- [ ] Player-specific collection and rewards.
- [ ] Shared activities and session progression.
- [ ] Save ownership and recovery rules.

## Phase 4 — Content and polish

- [x] Expand original creature roster and move set through the first evolution milestone.
- [ ] Expand original creature roster and move set beyond the first evolution milestone.
- [ ] Add more areas, NPCs, quests, and co-op challenges.
- [ ] Audio, animation, accessibility, settings, and controller support.
- [ ] Performance and compatibility passes.

## Phase 5 — Rust migration proof

- [ ] Create a Rust domain crate after the rules stabilize.
- [ ] Port one deterministic domain system.
- [ ] Compare Rust results against Godot reference fixtures.
- [ ] Implement the same logical multiplayer protocol in Rust.
- [ ] Prototype a Bevy client using shared data and protocol contracts.

## Release policy

No automatic GitHub Actions build workflow is planned. Validation and builds are manual until the project explicitly adopts a CI strategy.


## 0.3.0 — The Resonance

- [x] Russian and English interface, title screen and saved options.
- [x] Three persistent resonance-beacon discoveries with exploration rewards.
- [x] Nine original creature species available in the first two regions.
- [x] Legacy player saves remain compatible.
- [ ] Replace procedural placeholder scenery with a cohesive original art pass.
- [ ] Add animation, original sound effects and ambient music.
- [ ] Expand the Quieting story with more NPCs, locations and branching field assignments.
- [ ] Implement a real online lobby and synchronized player presence before shared co-op battles.


## 0.4.0 — Awakening

- [x] New profiles choose one of three starter companions before entering the world.
- [x] Add three original evolved species and three signature moves.
- [x] Unlock evolution at level 8 with preserved nickname, known moves, status, experience and proportional health.
- [x] Add a Creature Atlas that tracks owned species and hides uncollected entries.
- [x] Extend Nara's field-assignment chain with an evolution objective and rewards.
- [x] Keep profile versions 1 and 2 readable with save format version 3.
- [x] Add content validation and headless tests for evolution and the new quest.
- [ ] Replace procedural placeholder scenery and portraits with a cohesive original art pass.
- [ ] Add animation, sound effects, music, controller support and accessibility options.
- [ ] Implement online lobby and synchronized player presence before cooperative battles.


## 0.5.0 — The Living World

- [x] Replace the plain title card with an illustrated full-screen menu and animated fireflies.
- [x] Bundle Nunito Sans with Cyrillic glyphs and its SIL Open Font License.
- [x] Add a shared interface theme with refined panels, buttons, focus, hover and pressed states.
- [x] Expand window settings: resolution, fullscreen, VSync, UI scale, language and master volume.
- [x] Add layered ground detail, grass, broadleaf trees, water, ripples, bridge, field station and beacon artwork.
- [x] Keep the title menu, starter-selection overlay and exploration HUD from drawing over each other.
- [x] Add settings round-trip regression coverage.
- [ ] Replace the remaining procedural character/creature placeholders with a complete original sprite set and animation system.
- [ ] Add original soundtrack, ambient audio, battle sound effects and accessibility/controller remapping.
- [ ] Implement online lobby and synchronized player presence before cooperative battles.


## 0.6.0 — Moonfen

- [x] Extend the connected overworld with Moonfen Marsh, its own scenery, pools, reeds, boardwalk and refuge.
- [x] Gate the new region behind the three restored beacons and completion of the first evolution assignment.
- [x] Add an engine-independent region access and encounter-table service.
- [x] Add four original species, including Bogbud's Gloamroot evolution, and four new moves.
- [x] Add a three-step Moonfen quest chain using a new visit-region objective.
- [x] Add Yara's paid team-rest station and contextual interaction hint.
- [x] Preserve version-3 saves and add headless coverage for region access, encounter content and quest progression.
- [ ] Replace procedural character and creature art with finished sprite sheets and animation sets.
- [ ] Add original music, ambient audio, battle effects, controller remapping and accessibility options.
- [ ] Implement online lobby and host-authoritative shared exploration before co-op battles.


## 0.7.0 — Into 3D

- [x] Replace the 2D main/player scene with Node3D and CharacterBody3D.
- [x] Add an orbitable third-person Camera3D controlled by holding the right mouse button.
- [x] Build the connected woodland, trail and Moonfen environments from reusable 3D primitives.
- [x] Add real 3D explorer geometry, walking animation and collision.
- [x] Add a low-poly companion follower and visible 3D wild encounter models.
- [x] Replace flat creature portraits with animated 3D SubViewport previews.
- [x] Keep the existing battle, quest, evolution, inventory and save-domain systems.
- [x] Convert legacy map coordinates to a compact metre-scale 3D world without changing save version 3.
- [x] Add an individual low-poly silhouette and palette for each of the 16 original species.
- [x] Add shared AnimationPlayer rigs with idle, walk, attack, hit and faint states.
- [x] Reuse the same catalogue in exploration followers, wild encounters, previews and battles.
- [x] Move encounters to a separate 3D battle scene with its own SubViewport, World3D, arena and camera.
- [x] Add arena staging, hit/miss feedback and regression smoke coverage for the catalogue and battle scene.
- [ ] Replace the generated mesh catalogue with externally authored rigged assets when an original art pipeline is ready.
- [ ] Add original audio, controller remapping and accessibility options.
- [ ] Implement online co-op only after the single-player 3D loop is validated on real builds.

## 0.8.0 — Creatures Awakened

- [x] Build recognisable individual mesh silhouettes and palettes for all 16 original species.
- [x] Add reusable creature animation states: idle, walk, attack, hit and faint.
- [x] Share creature models across overworld companions, wild encounters, 3D previews and battle combatants.
- [x] Add a dedicated battle scene with its own SubViewport, camera, environment, arena geometry and action feedback.
- [x] Keep battles and progression local; no networking or multiplayer assumptions are introduced.
- [ ] Validate imports, gameplay and performance in Godot 4.8 on Windows and Linux via a manual build.
- [ ] Plan authored Blender/GLB assets only after the generated species catalogue and combat camera are stable.
