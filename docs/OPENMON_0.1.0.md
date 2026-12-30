# OpenMon 0.1.0 — Local Gameplay Prototype

## Included in this milestone

### Data loading

- Reads creature species, move definitions, and encounter tables from JSON under `godot/data`.
- Rejects malformed JSON, unsupported schema versions, duplicate IDs, missing referenced moves, and missing encounter species.
- Keeps content as plain dictionaries so another runtime can load the same documents.

### Creature instances and player team

- Creates runtime creature instances from species definitions.
- Calculates level-scaled stats using a documented prototype formula.
- Learns moves from the species learnset at the creature's current level.
- Tracks level, experience, health, status, species ID, and unique instance ID.
- Keeps a collection separate from the active party.
- Enforces a six-creature party limit and supports active creature switching.

### Grove Edge test location

- Adds a compact top-down 2D exploration area drawn from procedural shapes.
- Adds keyboard movement using WASD or arrow keys.
- Follows the player with a 2D camera.
- Clamps the player to the test map boundaries.

### Random encounters

- Uses a weighted JSON encounter table.
- Triggers encounters as the player walks.
- Uses a seeded random generator for encounter selection, level selection, battle hit rolls, and capture attempts.
- Includes three original test creatures: Mossbit, Pebblit, and Breezlet.

### Turn-based battle prototype

- Adds player move selection and uses per-move use counts.
- Resolves hit chance and damage through the deterministic BattleRules module.
- Gives the wild creature a turn after player actions.
- Supports switching a fainted creature, attempting to befriend a wild creature, and fleeing.
- Awards experience after a win and adds successfully befriended creatures to the collection.

The first damage formula is deliberately simple and is expected to change during balance work. It is deterministic and isolated from UI and engine state. The portable reference copies live under `/data`; matching runtime JSON files live under `/godot/data`.

### Save system

- Stores a versioned JSON profile under `user://saves/player_save.json`.
- Persists player location, encounter count, collection, party order, creature levels, experience, health, and move lists.
- Automatically saves periodically while exploring, and saves after important battle actions, resting, and window close.
- Rejects unsupported save versions rather than silently misreading data.

## Running

Open `godot/project.godot` in Godot 4.3 or a compatible Godot 4.x editor and press Run.

Controls:

- WASD or arrow keys: move.
- Walk around Grove Edge to trigger encounters.
- Select a move to attack.
- Befriend: attempt to recruit the wild creature.
- Switch: change the active party member.
- Run: attempt to leave the encounter.
- Rest: restore the full party.
- Save: write the current profile.

Headless tests:

```sh
godot --headless --path godot --script res://tests/test_openmon_010.gd
godot --headless --path godot --script res://tests/test_battle_rules.gd
```

The scripts are committed as test entry points. They still need to be executed with a local Godot 4 runtime before the milestone can be marked fully validated. For exported builds, set the non-resource export filter to include `*.json`; Godot does not automatically pack arbitrary JSON files by default.
