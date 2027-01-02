# Game Design Outline

## Core identity

OpenMon is a cooperative-first creature-collecting adventure built around discovering original creatures, learning how they behave, building a team, and exploring a world with friends.

The game will use its own setting, terminology, creature designs, progression, and visual identity. It will not reuse Pokémon characters, names, art, music, maps, or extracted game data.

## Core loop

1. Explore a region with friends.
2. Discover creatures, environmental events, and optional challenges.
3. Enter a turn-based encounter or battle.
4. Learn creature behavior and use an original bonding/recruitment mechanic.
5. Improve a personal collection and team.
6. Unlock new paths, activities, and co-op challenges.
7. Return to exploration with new options.

## Co-op pillars

- **Shared exploration:** players travel through the same session world.
- **Personal identity:** each player owns a separate profile, team, and collection.
- **Cooperative battles:** encounters should support coordinated choices and readable turn resolution.
- **Fair progression:** rewards and unlocks have explicit ownership rules.
- **Flexible participation:** leaving or reconnecting should not destroy another player's progress.

## Initial scope proposal

The first vertical slice should be intentionally small:

- One compact test area.
- Local player movement and camera.
- One original creature species.
- One encounter trigger.
- A minimal turn-based battle with a small set of actions.
- A local player profile and save/load round trip.

Networking comes after the local rules are understandable and testable. The first online milestone should add a lobby and synchronized player presence before attempting full shared battles.

## Design decisions still open

- Final world setting and narrative.
- Exact battle format and action economy.
- Creature attributes, growth, traits, and evolution/transformations.
- Recruitment/bonding rules.
- Shared versus instance-based quest progression.
- Long-term player count and dedicated-server support.
- Platform priorities and controller/UI requirements.

Decisions should be recorded in issues or updated here when the prototype provides evidence.


## Playable slice update — 0.2.0

The Wayfarer milestone expands the original test loop into a small field adventure:

- The connected test world now spans Grove Edge and Fernwood Trail, each with its own weighted encounter table.
- Campkeeper Nara offers a three-step quest chain: recruit a companion, win battles, then document wild sightings.
- Quests track capture, victory, and encounter events independently from the UI.
- Credits and capped item stacks are stored in the player profile. Field Tonics restore health; Bond Seeds improve the next recruitment attempt; the Trail Pack can buy supplies with earned credits.
- Six original creatures and eight moves populate the first encounter table. Creatures learn additional moves as they level.
- Element affinity adds a same-element bonus and a five-element advantage cycle: Grove → Stone → Wind → Tide → Ember → Grove.
- Solo exploration and combat are playable, with original procedural creature portraits in battle. Online co-op, shared battles, player-to-player trading, and remote persistence are not implemented in this milestone.


## Narrative and exploration update — 0.3.0 The Resonance

The first story arc begins after the **Quieting**: the old song that once travelled through the land's resonance beacons has faded. Creatures have become restless, and the remaining echoes are difficult to hear. Campkeeper Nara asks the player to investigate three ancient beacons: Westroot, Stillwater and Fernlight. Each discovery grants credits and experience; restoring all three grants a larger supply reward. The beacons are persistent world discoveries saved separately from the player's journal.

The field prototype now contains nine original creatures across the existing five elements. A title screen introduces the premise, and the settings panel supports Russian/English, windowed/fullscreen display, and master-volume control. These are local single-player systems; online co-op remains a future milestone and is not implied by the menu or narrative.


## Growth and collection update — 0.4.0 Awakening

New profiles choose one of three starter candidates (Mossbit, Pebblit or Breezlet); this choice is stored as the first owned creature and is not offered again on that profile. Each starter has one data-defined evolution at level 8: Mossbit becomes Elderbloom, Pebblit becomes Cragora, and Breezlet becomes Zephyroo. Evolution is a domain operation rather than a UI-only transformation: it changes species identity and base stats while preserving the player's nickname, known moves, experience, status and current-health ratio. Each evolved form learns an original signature move. The Creature Atlas lists the complete roster while masking species that the current player has not recruited. Nara's quest chain now ends with an evolution record objective. These systems are local and profile-owned; they do not imply online sharing or trading.


## Visual identity and options — 0.5.0 The Living World

The visual direction is a warm, painterly woodland with deep green shadows, teal water, golden path highlights and soft resonance light. The title menu uses an illustrated forest silhouette and an original grove spirit motif; the exploration map adds layered foliage, water, a footbridge, the field station and beacon landmarks. Nunito Sans is bundled and used as the game's shared UI font, including Cyrillic glyphs. Display options include window resolution, fullscreen, vertical sync and interface scale; language and master volume remain saved settings. The current environment art is still vector/procedural drawing rather than a finished hand-painted tile set, and character sprite/animation, audio and online co-op remain future work.


## Moonfen expansion — 0.6.0

Moonfen Marsh is a third connected region beyond Fernwood Trail. Its causeway remains sealed until the player has restored all three resonance beacons and completed Nara's first evolution assignment. This makes the marsh a story-earned exploration space rather than an early-game shortcut.

The region introduces Bogbud, Lanternay and Mirehorn, with Bogbud able to awaken into Gloamroot at level 10. Four new moves expand Tide, Grove, Ember and Stone tactics. Nara's follow-up chain asks the player to map the marsh, record local encounters and help a Bogbud reach its evolved form. Yara's refuge offers a full-team rest for 25 credits. This is a paid convenience, not a progression requirement.

All content remains data-driven. Region thresholds and encounter-table selection live in a small domain service, while the Godot client owns movement, map illustration and interaction presentation. Existing version-3 saves remain valid; players can reach the new area without a save migration.


## Third-person 3D direction — 0.7.0

OpenMon now uses a third-person 3D camera and a compact low-poly world. The player moves relative to the camera, turns toward travel direction and can orbit the camera while holding the right mouse button. The active creature follows as a visible companion. Wild encounters place a 3D creature in front of the player, while turn-based battle logic remains intact and creature windows render preview models in separate 3D SubViewports.

The connected world is built from runtime-generated primitive meshes so the first 3D pass needs no downloaded asset packs. Grove Edge, Fernwood Trail and Moonfen Marsh retain their map coordinates and progression gates, but coordinates are converted from the previous 2D map scale to metres. The save format stays at version 3. This release is a technical 3D foundation: the current models are procedural prototypes, not finished species-specific art or rigged animation sets.
