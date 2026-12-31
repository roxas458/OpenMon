# OpenMon 0.4.0 — Awakening

**Status:** source changes published to `main`; the manual Godot build must still be run and checked.

## Player-facing changes

- New profiles select Mossbit, Pebblit or Breezlet as their first companion. The choice occurs before exploration and is saved with the profile.
- Three starter evolution lines unlock at level 8: Mossbit → Elderbloom, Pebblit → Cragora and Breezlet → Zephyroo.
- Each evolved species has improved base statistics and an original signature move: Canopy Crash, Quake Bloom or Sky Lance.
- Evolution keeps the creature's existing nickname, known moves, experience, status and proportional current health.
- The Creature Atlas lists twelve species and counts owned copies. Unrecruited species remain hidden behind an unknown entry.
- Nara's quest chain continues with **A New Form**, asking the player to witness an evolution.

## Technical changes

- Save format is version 3. The loader continues to accept save versions 1 and 2.
- Evolution rules live in `EvolutionService` and `CreatureInstance`, not in presentation code.
- Creature and quest schemas now describe evolution links and the `evolve` objective.
- The Python content validator checks evolution targets, evolution levels, quest objective types and byte-identical content mirrors.
- The manual Actions workflow runs the 0.4.0 headless suite and labels artifacts `OpenMon-0.4.0-*`.

## Validation notes

The source has not yet been run through Godot in this environment. A successful Actions run is required before treating the downloadable Windows/Linux artifacts as verified. No online multiplayer, trading, cloud saves, controller support, finished soundtrack or final hand-painted art is included in this milestone.

## Build

Open **Actions → Build OpenMon → Run workflow**, select `all`, and download the ZIPs from the completed run's Artifacts section. The workflow remains manual-only.
