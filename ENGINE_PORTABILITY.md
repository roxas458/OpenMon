# Engine Portability and Rust Migration Plan

## Purpose

OpenMon starts as a Godot 4 project so that the first game prototype can be built quickly. The long-term goal is to make a Rust implementation possible without having to redesign the game's data, multiplayer rules, or save format.

This document is an architectural constraint, not a promise that a complete automatic source-code conversion will be possible. **GDScript gameplay systems will need to be reimplemented in Rust.** The work we can preserve is the behavior specification, tests, data contracts, protocol, assets, and save compatibility.

## Target architecture

Keep three layers separate:

1. **Domain / game rules** — creature stats, turns, battle resolution, statuses, progression, inventory rules, encounter selection, and deterministic simulation.
2. **Application services** — use cases such as starting an encounter, resolving a turn, joining a party, granting rewards, and saving a profile.
3. **Engine adapters** — Godot scenes, input, rendering, animation, audio, UI, physics, and transport integration.

The first two layers should communicate through ordinary data structures and explicit function calls. The engine adapter translates Godot events into application commands and renders returned state.

## Rules for the Godot implementation

### Do

- Use stable string IDs for creatures, moves, abilities, items, quests, locations, and player profiles.
- Store content in versioned JSON files validated against JSON Schema.
- Represent positions, durations, ranges, and other quantities with documented units.
- Pass plain values into game rules and return plain values from them.
- Inject random-number generators or seeds into encounter and battle logic.
- Make important game operations deterministic when given the same state, command, and random seed.
- Keep save files and network messages versioned.
- Write behavior tests for domain rules before adding engine-specific effects.
- Put Godot-specific code behind adapters with narrow interfaces.

### Avoid in domain logic

- `Node`, `Node3D`, `Resource`, `PackedScene`, `SceneTree`, or `Engine` references.
- Reading input or time directly from global Godot APIs.
- Accessing autoload singletons from game-rule code.
- Depending on scene paths, node names, animation tracks, or signal connection order.
- Using Godot object instance IDs as persistent creature or player identifiers.
- Storing authoritative battle or player progression only in scene state.

These APIs are appropriate inside the Godot presentation and runtime adapter. They should not leak into the domain layer.

## Stable boundaries

| Boundary | Contract |
| --- | --- |
| Game content | Versioned JSON documents + JSON Schema |
| Player and session saves | Versioned portable data, explicit migrations |
| Domain operations | Input state + command + deterministic result/events |
| Multiplayer | Versioned logical messages; transport is replaceable |
| Presentation | Engine-specific views driven by domain state |
| Assets | Source files in documented open formats where practical |

## Proposed Rust destination

The current candidate is:

- **Rust** for portable domain and server code.
- **Bevy** for a future Rust game client.
- A separate transport adapter for multiplayer networking.
- Shared JSON schemas and golden test cases so the Rust implementation can be checked against the Godot prototype's expected behavior.

Do not introduce Bevy into the current Godot prototype merely to prepare for the port. Add the Rust workspace when the first vertical slice has stable rules and test cases.

## Migration stages

1. **Now — portability contracts:** define IDs, content schemas, save/protocol versions, and engine boundaries.
2. **Godot vertical slice:** implement movement, encounters, one creature, and a small battle loop while keeping rules isolated.
3. **Behavior specification:** add deterministic test cases and example input/output fixtures for important systems.
4. **Rust domain crate:** reimplement one system at a time and compare its results with the fixtures.
5. **Rust multiplayer service:** implement the same protocol and validate session behavior with the Godot client.
6. **Bevy client prototype:** recreate a small area and connect it to the Rust domain/network layers.
7. **Feature parity and migration:** port the remaining presentation and gameplay systems, then decide whether Godot remains a supported client.

## Definition of a successful port

The Rust implementation must be able to:

- Load the same content documents.
- Read or migrate the documented save format.
- Produce equivalent results for the agreed deterministic domain test cases.
- Exchange compatible logical multiplayer messages.
- Run without depending on Godot libraries or runtime services.

The Godot prototype remains the reference implementation until each Rust subsystem passes its corresponding behavior tests.
