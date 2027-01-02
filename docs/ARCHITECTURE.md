# Architecture Overview

## Current status

This is the initial target architecture. It defines boundaries before gameplay systems are implemented; it is not a claim that all listed systems already exist.

## High-level modules

### 1. Domain

Pure game rules and state transitions:

- Creatures, attributes, growth, traits, and team composition.
- Moves, turn order, battle actions, statuses, and battle outcomes.
- Encounters and creature recruitment.
- Player progression, inventory, quests, and rewards.
- Rules for shared and player-specific world state.

Domain code must not render, play audio, read input, access files directly, or open network connections.

### 2. Application

Coordinates domain operations:

- Start or leave an encounter.
- Submit and resolve a battle action.
- Recruit a creature and add it to a player's collection.
- Join a co-op session.
- Grant rewards and persist a profile.
- Request a versioned save or load operation.

Application services validate commands and return state updates or domain events. They do not depend on a particular game engine.

### 3. Engine adapters

The initial Godot adapter handles:

- Scene lifecycle, camera, input, movement presentation, animations, and audio.
- Menus, HUD, accessibility, and settings.
- Mapping engine input into application commands.
- Rendering domain state and playing effects after state changes.
- Initial transport integration, isolated behind the protocol boundary.

A future Bevy adapter will provide equivalent responsibilities without changing the domain contracts.

### 4. Infrastructure

- Content loading and schema validation.
- Save serialization and version migrations.
- Multiplayer transport and session lifecycle.
- Logging and diagnostics.

Infrastructure implementations may change between Godot and Rust as long as their external contracts remain compatible.

## State ownership

| State | Authority |
| --- | --- |
| Local UI and camera | Local client |
| Player input intent | Owning client, validated by host/server |
| Shared encounter and battle state | Host/server |
| Personal collection and progression | Host/server validates; each profile has a distinct owner |
| Static creature and move definitions | Versioned game content |
| Save checkpoints | Host/server or trusted local single-player save service |

Never trust a client-provided final result such as damage, capture success, reward quantity, or quest completion. Clients send intents; the authority validates and resolves them.

## Co-op session model

The initial target is a small session of 2–4 players. Solo play should use the same application/domain rules without requiring a network connection.

- Each player has a distinct profile and creature collection.
- The party shares a world session and session-level progress.
- Player-specific rewards and progression are recorded separately.
- The host/server owns the canonical shared state.
- Disconnect and reconnect behavior must be explicit; do not silently transfer ownership of a player profile.

## Suggested module boundaries

The Godot implementation can begin with folders/modules corresponding to:

- `domain/creatures`
- `domain/battle`
- `domain/encounters`
- `domain/progression`
- `application/session`
- `application/battle`
- `adapters/godot`
- `infrastructure/content`
- `infrastructure/saves`
- `infrastructure/network`

The first vertical slice should implement only the minimum necessary modules. Do not create empty abstractions for systems that have no concrete use yet.


## Creature growth

`CreatureInstance` owns deterministic instance creation, experience, level-up move learning and evolution data transfer. `EvolutionService` checks the species definition's evolution target and level requirement, then delegates the actual transformation to the instance domain module. The UI supplies the species catalog but does not calculate evolved stats. Creature species, moves and evolution links remain portable JSON under `/data` and are mirrored byte-for-byte under `/godot/data`.


## Regional access and world routing — 0.6.0

RegionAccessService owns the pure rules for mapping a world coordinate to a named region, deciding whether Moonfen is accessible, and selecting the encounter table for that region. Access requires all three beacon discoveries plus completion of quest.new_form. The Godot adapter enforces the returned boundary and renders the world; the domain service itself has no scene-tree or rendering dependency.


## 3D engine adapter — 0.7.0

The Godot presentation layer now uses Node3D for the main world and CharacterBody3D for the explorer. world_builder.gd creates the environment as MeshInstance3D objects, lights and collision bodies. The engine-independent region access, battle, creature, quest, inventory and save services retain their plain-data interfaces. A conversion adapter maps legacy 2D map coordinates (X/Y) to 3D world coordinates (X/Z) in metres, so the version-3 player profile remains portable.


## 3D creature presentation (0.8.0)

`godot/scripts/world/creature_model_factory.gd` is the single source for the 16 original creature silhouettes and palettes. It assembles lightweight low-poly mesh parts and provides a shared AnimationPlayer rig with idle, walk, attack, hit and faint states. The overworld follower, visible wild encounter, 3D preview and battle scene all use this catalogue.

`godot/scenes/battle_stage.tscn` is rendered inside its own SubViewport and owns a separate World3D, arena, camera and environment. The battle domain remains in `scripts/domain/battle`; the stage only reacts to already-resolved actions and never decides damage, turn order, capture chances or rewards.
