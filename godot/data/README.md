# Godot Runtime Content

The Godot project imports content from this directory at runtime through `res://data`.

The repository-root `/data` directory documents the engine-independent content contract and is the reference copy for schemas and examples. During the Godot-first phase, runtime content is mirrored here so Godot can import and package it reliably.

When editing a content definition, update both locations in the same commit:

- `/data/...` — portable reference data.
- `/godot/data/...` — Godot runtime copy.

Keep IDs and schema versions identical. A future content synchronization tool can remove this manual mirroring step.
