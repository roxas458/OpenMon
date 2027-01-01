# OpenMon 0.6.0 — Moonfen

OpenMon 0.6.0 expands the local adventure beyond Fernwood Trail with a third region, a new creature family and another chapter in Nara's field assignments.

## Moonfen Marsh

Moonfen is a connected eastern wetland with shallow pools, reed beds, willow silhouettes, timber causeways and a refuge maintained by Yara. The path opens only after the player has restored all three resonance beacons and completed Nara's first evolution assignment. A locked causeway prevents sequence-skipping while leaving all earlier regions accessible.

## New creatures and moves

Four original species join the roster:

- **Bogbud** — a Tide/Grove marsh creature that evolves into **Gloamroot** at level 10.
- **Gloamroot** — an evolved marsh guardian with stronger defensive and focus attributes.
- **Lanternay** — a swift Wind/Ember glider.
- **Mirehorn** — a durable Stone/Tide guardian.

Four moves expand combat: Mire Surge, Willow Whip, Lantern Dart and Bog Breaker. All are data-driven and included in both portable and Godot runtime content folders.

## New field assignments

Nara's new chain asks the player to map Moonfen, record six local encounters and help a Bogbud evolve. Progress uses the shared quest service; the new visit_region objective is handled by the domain layer and validated by both content pipelines.

## Yara's refuge

Yara can restore the entire creature collection for 25 credits. The interaction has a contextual hint and the cost is deducted before healing. The service is optional and is not required to complete the region's quests.

## Compatibility and validation

- Existing version-3 save files remain readable; no save-version migration was necessary.
- The Godot client remains a local single-player pre-alpha.
- New region routing lives in an engine-independent domain service.
- The manual Actions workflow runs the new 0.6.0 region/content/quest regression suite before exporting Windows x64 and Linux x64.

Online co-op, synchronized shared battles, trading, complete sprite sheets and original audio are still future work.