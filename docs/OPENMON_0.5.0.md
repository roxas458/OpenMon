# OpenMon 0.5.0 — The Living World

**Status:** source changes published to `main`; run the manual workflow to verify the Godot import, tests and exports.

## Visual update

- New full-screen illustrated title screen with animated fireflies, layered hills, moonlight and an original grove-spirit mascot.
- Bundled Nunito Sans variable font, with Latin and Cyrillic glyphs, applied through a shared Godot Theme.
- Refined translucent panels, soft shadows, rounded buttons and hover/pressed/focus styles.
- Expanded world illustration: textured grass, layered broadleaf trees, fern clusters, flower beds, stones, reflective ponds, footbridge, field station and resonance beacons.
- The title menu hides the exploration HUD; starter selection and resume transitions reveal the correct layer.
- The explorer now has a layered original vector outfit, field pack, leaf badge, and a light walk-cycle bob.

## Settings

- Russian and English language choice.
- Window resolutions: 1280×720, 1440×810, 1600×900 and 1920×1080.
- Fullscreen and VSync toggles.
- Interface scale presets: small, normal and large.
- Master volume.
- Settings are stored in the existing `user://settings.cfg`; existing settings files receive safe defaults for new options.

## Technical and compatibility notes

- Save profile format is unchanged from 0.4.0.
- Added a headless settings round-trip test, registered in the manual GitHub Actions workflow.
- GitHub Actions remains manual-only (`workflow_dispatch`); there are no automatic push or pull-request builds.
- Nunito Sans is distributed under SIL Open Font License 1.1; the license is included with the font and attribution is recorded in `THIRD_PARTY_NOTICES.md`.

## Still not included

OpenMon remains a local single-player pre-alpha. The map uses layered procedural/vector artwork; a full hand-painted tileset, full sprite sheets and animation sets for all creatures, original soundtrack, controller remapping and online multiplayer are not yet implemented. The source has not yet been executed by Godot in this environment, so a successful manual Actions run is required before calling the build verified.
