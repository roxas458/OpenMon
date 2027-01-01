#!/usr/bin/env python3
"""Validate portable OpenMon content and its Godot runtime mirror."""

from __future__ import annotations

import json
import sys
from pathlib import Path

GROUPS = ("creatures", "moves", "encounters", "items", "quests", "schemas")
CONTENT_GROUPS = ("creatures", "moves", "encounters", "items", "quests")


class ValidationError(Exception):
    pass


def load_folder(folder: Path) -> dict[str, dict]:
    if not folder.is_dir():
        raise ValidationError(f"Missing content directory: {folder}")
    files = sorted(folder.glob("*.json"))
    if not files:
        raise ValidationError(f"No JSON content found in {folder}")
    result: dict[str, dict] = {}
    for path in files:
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            raise ValidationError(f"{path}: {exc}") from exc
        if not isinstance(data, dict):
            raise ValidationError(f"{path}: top-level JSON value must be an object")
        if path.parent.name != "schemas":
            if data.get("schema_version") != 1:
                raise ValidationError(f"{path}: schema_version must be 1")
            record_id = data.get("id")
            if not isinstance(record_id, str) or not record_id:
                raise ValidationError(f"{path}: missing content id")
            if record_id in result:
                raise ValidationError(f"{path}: duplicate id {record_id}")
            result[record_id] = data
    return result


def validate() -> None:
    content: dict[str, dict[str, dict]] = {}
    for group in GROUPS:
        source = Path("data") / group
        runtime = Path("godot/data") / group
        if not source.is_dir() or not runtime.is_dir():
            raise ValidationError(f"Missing portable/runtime folder pair for {group}")
        source_names = {p.name for p in source.glob("*.json")}
        runtime_names = {p.name for p in runtime.glob("*.json")}
        if source_names != runtime_names:
            missing_runtime = sorted(source_names - runtime_names)
            missing_source = sorted(runtime_names - source_names)
            raise ValidationError(
                f"{group}: content mirror mismatch; missing runtime={missing_runtime}, "
                f"missing portable={missing_source}"
            )
        for filename in sorted(source_names):
            if (source / filename).read_bytes() != (runtime / filename).read_bytes():
                raise ValidationError(f"{group}/{filename}: portable and runtime copies differ")
        content[group] = load_folder(source)

    creatures = content["creatures"]
    moves = content["moves"]
    encounters = content["encounters"]
    items = content["items"]
    quests = content["quests"]

    if len(creatures) < 16:
        raise ValidationError("Expected at least sixteen original creature definitions for the 0.6.0 Moonfen update")
    if len(moves) < 15:
        raise ValidationError("Expected at least fifteen original move definitions for the 0.6.0 Moonfen update")
    if len(encounters) < 3:
        raise ValidationError("Expected three regional encounter tables for the 0.6.0 Moonfen update")
    if len(moves) < 8:
        raise ValidationError("Expected at least eight move definitions")
    if len(items) < 2 or len(quests) < 3:
        raise ValidationError("Expected the v0.2 item catalog and quest chain")

    for creature_id, creature in creatures.items():
        stats = creature.get("base_stats")
        elements = creature.get("elements")
        if not isinstance(stats, dict) or not stats or any(int(v) < 1 for v in stats.values()):
            raise ValidationError(f"{creature_id}: invalid base_stats")
        if not isinstance(elements, list) or not elements:
            raise ValidationError(f"{creature_id}: at least one element is required")
        for learned in creature.get("learnset", []):
            if learned.get("move_id") not in moves:
                raise ValidationError(f"{creature_id}: unknown move {learned.get('move_id')}")
            if int(learned.get("unlock_level", 0)) < 1:
                raise ValidationError(f"{creature_id}: unlock_level must be positive")
        evolution = creature.get("evolution")
        if evolution:
            target = evolution.get("target_species_id")
            unlock_level = int(evolution.get("unlock_level", 0))
            if target not in creatures or target == creature_id:
                raise ValidationError(f"{creature_id}: invalid evolution target {target}")
            if not 2 <= unlock_level <= 100:
                raise ValidationError(f"{creature_id}: evolution unlock_level must be 2..100")

    for move_id, move in moves.items():
        if move.get("category") not in ("physical", "focus"):
            raise ValidationError(f"{move_id}: unsupported category")
        if not 1 <= int(move.get("accuracy", 0)) <= 100:
            raise ValidationError(f"{move_id}: accuracy must be 1..100")
        if int(move.get("power", -1)) < 0 or int(move.get("uses", 0)) < 1:
            raise ValidationError(f"{move_id}: invalid power or uses")

    for table_id, table in encounters.items():
        entries = table.get("entries")
        if not isinstance(entries, list) or not entries:
            raise ValidationError(f"{table_id}: encounter entries are required")
        for entry in entries:
            species_id = entry.get("species_id")
            minimum = int(entry.get("min_level", 0))
            maximum = int(entry.get("max_level", 0))
            if species_id not in creatures or int(entry.get("weight", 0)) < 1:
                raise ValidationError(f"{table_id}: invalid species or weight in {entry}")
            if minimum < 1 or maximum < minimum or maximum > 100:
                raise ValidationError(f"{table_id}: invalid level range in {entry}")

    for item_id, item in items.items():
        effect = item.get("effect")
        if int(item.get("max_stack", 0)) < 1:
            raise ValidationError(f"{item_id}: max_stack must be positive")
        if effect == "heal_active" and int(item.get("heal_amount", 0)) < 1:
            raise ValidationError(f"{item_id}: heal_amount must be positive")
        elif effect == "capture_bonus" and not 1 <= int(item.get("capture_bonus", 0)) <= 30:
            raise ValidationError(f"{item_id}: capture_bonus must be 1..30")
        elif effect not in ("heal_active", "capture_bonus"):
            raise ValidationError(f"{item_id}: unsupported effect {effect}")

    for quest_id, quest in quests.items():
        if quest.get("objective_type") not in ("capture", "win", "encounter", "evolve", "visit_region"):
            raise ValidationError(f"{quest_id}: unsupported objective type")
        if int(quest.get("objective_target", 0)) < 1:
            raise ValidationError(f"{quest_id}: objective_target must be positive")
        prerequisite = quest.get("prerequisite_id", "")
        if prerequisite and prerequisite not in quests:
            raise ValidationError(f"{quest_id}: missing prerequisite {prerequisite}")
        rewards = quest.get("rewards", {})
        if int(rewards.get("credits", -1)) < 0:
            raise ValidationError(f"{quest_id}: invalid credit reward")
        for item_id, amount in rewards.get("items", {}).items():
            if item_id not in items or int(amount) < 1:
                raise ValidationError(f"{quest_id}: invalid item reward {item_id}")

    # Reject prerequisite cycles so the journal cannot dead-end.
    visited: set[str] = set()
    active: set[str] = set()

    def visit(quest_id: str) -> None:
        if quest_id in active:
            raise ValidationError(f"Quest prerequisite cycle includes {quest_id}")
        if quest_id in visited:
            return
        active.add(quest_id)
        prerequisite = str(quests[quest_id].get("prerequisite_id", ""))
        if prerequisite:
            visit(prerequisite)
        active.remove(quest_id)
        visited.add(quest_id)

    for quest_id in quests:
        visit(quest_id)

    print(
        "OpenMon content validation passed: "
        f"{len(creatures)} creatures, {len(moves)} moves, "
        f"{len(encounters)} encounter tables, {len(items)} items, "
        f"{len(quests)} quests; portable and Godot copies match."
    )


if __name__ == "__main__":
    try:
        validate()
    except (ValidationError, OSError, ValueError, TypeError) as exc:
        print(f"Content validation failed: {exc}", file=sys.stderr)
        raise SystemExit(1)
