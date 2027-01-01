extends RefCounted

## Portable world-region routing rules. No Node or rendering dependencies.

const FERNWOOD_START_X: float = 2300.0
const MOONFEN_START_X: float = 3900.0
const MOONFEN_END_X: float = 5200.0
const PLAYER_RADIUS: float = 14.0


static func is_moonfen_unlocked(beacon_count: int, awakening_quest_completed: bool) -> bool:
	return beacon_count >= 3 and awakening_quest_completed


static func location_for_x(x: float, beacon_count: int, awakening_quest_completed: bool) -> String:
	if x >= MOONFEN_START_X and is_moonfen_unlocked(beacon_count, awakening_quest_completed):
		return "Moonfen Marsh"
	if x >= FERNWOOD_START_X:
		return "Fernwood Trail"
	return "Grove Edge"


static func encounter_table_id(location: String) -> String:
	match location:
		"Moonfen Marsh":
			return "encounter.moonfen_marsh"
		"Fernwood Trail":
			return "encounter.fernwood_trail"
		_:
			return "encounter.grove_edge"


static func maximum_reachable_x(beacon_count: int, awakening_quest_completed: bool) -> float:
	if is_moonfen_unlocked(beacon_count, awakening_quest_completed):
		return MOONFEN_END_X - PLAYER_RADIUS
	return MOONFEN_START_X - PLAYER_RADIUS - 1.0
