# OpenMon 0.3.0 — The Resonance

OpenMon 0.3.0 is a major usability and exploration update.

## What's new

- Russian and English interface, including the HUD, battle actions, journal, inventory, item names and creature names.
- New title screen with Continue/Begin, Settings and Quit.
- Persistent settings: language, fullscreen mode and master volume. Settings are stored independently from the game save.
- New story hook: the Quieting has silenced the old song that linked the land's resonance beacons.
- Three world landmarks: Westroot, Stillwater and Fernlight. Discoveries persist in the player save.
- Exploration rewards: 25 credits and 20 experience per beacon; restoring all three grants 100 additional credits and two Field Tonics.
- Three new original creatures: Fernling, Flintmole and Cloudpup (nine total).
- Manual GitHub Actions workflow now runs the 0.3.0 regression suite and names artifacts OpenMon-0.3.0-*.

## Compatibility

Existing 0.1.x and 0.2.0 saves remain readable. The new settings file is independent of the save slot.

## Known limitations

This is still a local single-player pre-alpha. Online co-op, player trading, controller rebinding, original music and final hand-painted environment art are not included yet. The master-volume option controls the Godot Master bus; the current prototype does not ship a music or sound-effect library.

## Build

Run Actions → Build OpenMon → Run workflow and select all, windows or linux. The workflow remains manual-only.
