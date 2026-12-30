# Game Data

Content is stored as versioned JSON documents so it can be loaded by Godot now and by Rust later.

## Rules

- Use stable lowercase IDs. Once an ID is referenced by a save or network message, do not rename it casually.
- Keep display names and descriptions separate from IDs.
- Add fields through the relevant JSON Schema and document their meaning.
- Use SI units for physical dimensions and seconds for durations.
- Do not store runtime node paths, resource instance IDs, or engine object references in content.
- Prefer additive schema changes. Breaking changes require a schema version change and migration notes.
- All creature and move definitions in this repository must be original.

## Current documents

- `schemas/creature.schema.json` — creature species definitions.
- `schemas/move.schema.json` — battle move definitions.
- `creatures/` — original species definitions (Mossbit, Pebblit, Breezlet).
- `moves/` — original battle move definitions (Vine Tap, Pebble Pop, Gust Nudge).
- `encounters/grove_edge.json` — weighted wild encounter table.
- `schemas/encounter.schema.json` — encounter table schema.

These definitions demonstrate the portable format; balance values are provisional. The Godot runtime loads its mirrored copies from `/godot/data` because it cannot reference files outside its project root. Keep both copies synchronized in the same commit.
