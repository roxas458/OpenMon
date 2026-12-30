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
