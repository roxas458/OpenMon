# OpenMon 0.2.0 — Wayfarer

## Release focus

The first prototype proved that movement, encounters, turn-based combat, collection, and local saves could run as an exported desktop game. Wayfarer turns that proof into a fuller local gameplay loop.

## Gameplay

- Explore Grove Edge and travel east into Fernwood Trail. Meet Campkeeper Nara at the field station in Grove Edge. Press **E** nearby to accept the next available assignment.
- Press **J** to open the Field Journal and review quest progress.
- Press **I** to open the Trail Pack. Field Tonics restore the active companion outside combat.
- During combat, use **Tonic** to restore health or **Bond Seed** to strengthen the next Befriend attempt.
- Recruit wild companions, win encounters, gain experience, and unlock new moves at their learnset levels.
- The Grove Edge and Fernwood Trail regions each have their own weighted encounter table, together featuring six original creatures.

## New portable systems

- QuestService: prerequisite-aware quest acceptance, progress events, completion, and portable state.
- InventoryService: validated item counts and consumption.
- BattleRules: same-element affinity and a deterministic elemental advantage cycle.
- Save format v2: stores credits, inventory, and quest state while continuing to read v1 profiles.

## Scope boundaries

This is still a local single-player milestone. Online lobbies, synchronized co-op exploration, shared battles, trading, cloud saves, audio, and finished sprite art are not implemented in this release.

## Validation

The manual GitHub Actions workflow runs the 0.1.0 regression suite, the 0.2.0 domain suite, and deterministic battle-rule tests before exporting Windows x64 and Linux x64 builds.
