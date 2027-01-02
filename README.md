# OpenMon

**OpenMon** is an open-source cooperative creature-collecting RPG. It focuses on shared exploration, turn-based creature battles, collection, progression, and a persistent world that friends can experience together.

The first playable implementation uses **Godot 4 + GDScript**. The project is deliberately organized so that its game rules, content formats, save data, and multiplayer protocol can later be reimplemented in **Rust**, with **Bevy** as the current candidate for a Rust game client.

> OpenMon is an independent project inspired by the creature-collecting genre. It is not affiliated with, endorsed by, or sponsored by Nintendo, Game Freak, or The Pokémon Company. The project will use original creatures, names, art, audio, story, and other assets. No Pokémon game files or copyrighted assets are included.

## Project goals

- Cooperative-first gameplay for small groups, with solo play considered during design.
- Explore a connected world, discover original creatures, and build a team.
- Turn-based battles designed to work in both solo and multiplayer sessions.
- Player-owned progression and save data, with clear rules for shared world progress.
- Host-authoritative multiplayer with a versioned, engine-independent protocol.
- Portable JSON-based game data and stable identifiers.
- A clean separation between game rules and engine-specific presentation/runtime code.

## Technology direction

| Area | Initial implementation | Long-term direction |
| --- | --- | --- |
| Game client | Godot 4, GDScript | Rust + Bevy (candidate) |
| Game rules | Engine-independent GDScript modules and data contracts | Rust domain crate |
| Content | Versioned JSON + JSON Schema | Same portable formats |
| Multiplayer | Godot transport adapter behind a protocol boundary | Rust server/client transports |
| Save data | Versioned player/session data | Backward-compatible portable format |

The Rust/Bevy port is a planned migration, not an existing feature. See [ENGINE_PORTABILITY.md](ENGINE_PORTABILITY.md) for the rules that keep that path realistic.

## Repository layout

```text
OpenMon/
├── data/
│   ├── creatures/          # Portable original creature definitions
│   ├── moves/              # Portable original move definitions
│   ├── encounters/         # Weighted encounter tables
│   ├── items/              # Portable item definitions
│   ├── quests/             # Portable quest definitions
│   └── schemas/            # JSON Schemas for portable content
├── scripts/
│   └── validate_content.py # Portable data and mirror validation
├── .github/
│   └── workflows/build.yml # Manual desktop build on GitHub Actions
├── docs/
│   ├── OPENMON_0.7.0.md
│   ├── OPENMON_0.6.0.md
│   ├── OPENMON_0.5.0.md
│   ├── ARCHITECTURE.md
│   ├── GAME_DESIGN.md
│   ├── NETWORK_PROTOCOL.md
│   ├── ROADMAP.md
│   └── OPENMON_0.1.0.md
├── godot/
│   ├── data/               # Runtime mirror of portable JSON content
│   ├── scenes/             # Exploration and player scenes
│   ├── scripts/            # Data, domain, save, and presentation code
│   ├── tests/              # Headless gameplay tests
│   └── scripts/domain/      # Battle, creature, inventory, and quest rules
│   ├── export_presets.cfg
│   └── project.godot
├── CONTRIBUTING.md
└── ENGINE_PORTABILITY.md
```

## Current status

**Phase:** 0.8.0 Creatures Awakened / local pre-alpha.

The 0.8.0 update gives all 16 original species their own low-poly silhouette and palette, with a shared animation rig for idle, walking, attacks, hit reactions and fainting. The same catalogue is used by overworld companions, wild encounters, 3D previews and a dedicated battle arena with its own camera and world. The overworld now has instanced meadow grass and flowers, scattered stones and decorative mushroom clusters. Existing version-3 saves remain compatible. This is still a local single-player pre-alpha: online co-op, imported artist-authored creature assets and original audio are not implemented. See [docs/OPENMON_0.8.0.md](docs/OPENMON_0.8.0.md).

## Getting started

1. Install Godot 4.8 or a compatible Godot 4.x release.
2. Import `godot/project.godot` in the Godot Project Manager.
3. Run the project to explore Grove Edge and encounter original creatures.

Run the headless gameplay regression suites from the repository root:

```sh
godot --headless --path godot --script res://tests/test_openmon_010.gd
godot --headless --path godot --script res://tests/test_openmon_020.gd
godot --headless --path godot --script res://tests/test_openmon_030.gd
godot --headless --path godot --script res://tests/test_openmon_040.gd
godot --headless --path godot --script res://tests/test_openmon_050.gd
godot --headless --path godot --script res://tests/test_openmon_060.gd
godot --headless --path godot --script res://tests/test_openmon_070.gd
godot --headless --path godot --script res://tests/test_openmon_080.gd
godot --headless --path godot --script res://tests/test_battle_rules.gd
```

For exported builds, include `*.json` in the non-resource export filter so the runtime content and encounter files are packed.

No Rust toolchain is needed for the initial Godot prototype.

## Build without installing Godot locally

You do not need Godot on your computer to get a playable build. Open the repository's **Actions** tab, choose **Build OpenMon**, press **Run workflow**, and select `all`, `windows`, or `linux`. Download the ZIP from the completed run's **Artifacts** section.

The workflow is manual-only. It downloads the official Godot 4.8 editor and matching export templates on GitHub's runner, validates the portable JSON content and mirrors, runs the gameplay, settings, species-catalogue and battle-stage regression tests, then exports standalone Windows x64 and/or Linux x64 builds. The exported game includes its runtime; installing Godot or the editor is not required to play.

See [docs/BUILDING.md](docs/BUILDING.md) for details. The first Actions run is still required to verify the build end to end.

## Development principles

- Keep game rules independent from Godot nodes, resources, signals, and scene-tree lifecycle.
- Keep `/data` and `/godot/data` synchronized; `/data` is the portable reference copy.
- Keep content in versioned data files rather than hardcoding it into scenes.
- Preserve backward compatibility when expanding player saves and validate domain systems with headless tests.
- Treat the server as authoritative for shared multiplayer state.
- Never let one player's save overwrite another player's personal progression.
- Prefer small, reviewable changes and manual validation. No automatic build workflows are configured.

## License

The repository includes an MIT license for the project code. Third-party dependencies and any future external assets must retain their own licenses and attribution requirements; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Disclaimer

OpenMon is an unofficial, independent work. All creature designs, names, characters, locations, music, sound effects, story, branding, and other original creative material will be created for this project. References to other games describe genre inspiration only.
