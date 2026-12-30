# Contributing

Thanks for your interest in OpenMon. The project is in its foundation phase, so consistency and portability matter more than adding large amounts of content quickly.

## Before changing code

1. Read [ENGINE_PORTABILITY.md](ENGINE_PORTABILITY.md).
2. Read the relevant design document under `docs/`.
3. Keep unrelated changes in separate commits where practical.
4. Do not add copyrighted game assets, extracted game files, or third-party material without a clear right to redistribute it.

## Code and architecture

- Keep domain rules independent from Godot scene nodes and engine singletons.
- Use stable, namespaced IDs for all persistent content.
- Use the existing JSON schemas when adding creature or move data.
- Add or update deterministic examples/tests when changing battle or progression rules.
- Keep network commands explicit and validate them on the authoritative host/server.
- Do not introduce automatic GitHub Actions build workflows without an explicit project decision.

## Content

- New creatures, moves, locations, characters, and story material must be original.
- Keep content definitions data-driven.
- Validate JSON syntax and ensure every content file follows its schema.
- Document new schema fields and their units/meaning.

## Commit messages

Use concise imperative messages, for example:

- `Add creature content schema`
- `Document host-authoritative battle flow`
- `Implement encounter selection rules`

## Validation

For the current foundation, review JSON syntax, inspect Godot project files, and run the Godot project locally when a compatible editor/runtime is available. Report any validation that could not be performed; do not describe an unrun build as successful.
