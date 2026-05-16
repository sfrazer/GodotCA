extends Node

signal unlock_threshold_reached(resource_name: String)
signal resource_added(resource: String, amount: float)
signal research_unlocked(node_id: String)
signal prestige_reset_complete

var cascade_fired: bool = false
var pending_unlock_show: Dictionary = {}

var game_state: Dictionary = _default_state()

func _ready() -> void:
	if not load_game():
		apply_prestige_starting_bonuses()

# --- Resource mutations ---

func add_resource(resource: String, amount: float) -> void:
	game_state.resources[resource] = game_state.resources.get(resource, 0.0) + amount
	match resource:
		"stardust":        game_state.stats.total_stardust += amount
		"lunar_essence":   game_state.stats.total_lunar_essence += amount
		"solar_flare":     game_state.stats.total_solar_flare += amount
	resource_added.emit(resource, amount)
	_check_unlock_thresholds(resource)

func spend_resource(resource: String, amount: float) -> bool:
	if game_state.resources.get(resource, 0.0) < amount:
		return false
	game_state.resources[resource] -= amount
	match resource:
		"stardust":        game_state.stats.spent_stardust += amount
		"lunar_essence":   game_state.stats.spent_lunar_essence += amount
		"solar_flare":     game_state.stats.spent_solar_flare += amount
	return true

func _check_unlock_thresholds(resource: String) -> void:
	if resource == "stardust" and not game_state.unlocks.lunar_essence:
		var threshold: float = 750.0 if "moongate" in game_state.prestige.upgrades else 1000.0
		if game_state.resources.stardust >= threshold:
			game_state.unlocks.lunar_essence = true
			unlock_threshold_reached.emit("lunar_essence")
	elif resource == "lunar_essence" and not game_state.unlocks.solar_flare:
		var threshold: float = 750.0 if "sun_door" in game_state.prestige.upgrades else 1000.0
		if game_state.resources.lunar_essence >= threshold:
			game_state.unlocks.solar_flare = true
			unlock_threshold_reached.emit("solar_flare")

# --- Research ---

func unlock_research(node_id: String) -> void:
	if not game_state.research.has(node_id):
		game_state.research.append(node_id)
		research_unlocked.emit(node_id)

# --- Prestige ---

func get_prestige_shard_gain() -> int:
	var sd: float = game_state.stats.total_stardust
	var le: float = game_state.stats.total_lunar_essence
	var sf: float = game_state.stats.total_solar_flare
	return int(floor(sqrt(sd / 5000.0) + le / 1000.0 + sf / 500.0))

func get_prestige_multiplier() -> float:
	return 1.0 + game_state.prestige.shards * 0.10

func apply_prestige_starting_bonuses() -> void:
	if "starter_stardust" in game_state.prestige.upgrades:
		game_state.resources.stardust += 500.0
	if "ancient_memory" in game_state.prestige.upgrades:
		if not "root" in game_state.research:
			game_state.research.append("root")

func prestige_reset() -> bool:
	var gained: int = get_prestige_shard_gain()
	if gained < 1:
		return false
	var saved_achievements: Array = game_state.achievements.duplicate()
	var saved_prestige: Dictionary = game_state.prestige.duplicate(true)
	saved_prestige.shards += gained
	saved_prestige.count += 1
	reset_game()
	game_state.achievements = saved_achievements
	game_state.prestige = saved_prestige
	apply_prestige_starting_bonuses()
	prestige_reset_complete.emit()
	save_game()
	return true

# --- Save / Load ---

func save_game() -> void:
	var file := FileAccess.open("user://save.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(_serializable_state()))

func load_game() -> bool:
	if not FileAccess.file_exists("user://save.json"):
		return false
	var file := FileAccess.open("user://save.json", FileAccess.READ)
	if not file:
		return false
	var data = JSON.parse_string(file.get_as_text())
	if data == null or typeof(data) != TYPE_DICTIONARY:
		return false
	deep_merge(game_state, data)
	return true

func reset_game() -> void:
	game_state = _default_state()

func deep_merge(target: Dictionary, source: Dictionary) -> void:
	for key in source:
		if key in target and typeof(target[key]) == TYPE_DICTIONARY and typeof(source[key]) == TYPE_DICTIONARY:
			deep_merge(target[key], source[key])
		else:
			target[key] = source[key]

# --- Internal ---

func _serializable_state() -> Dictionary:
	return game_state.duplicate(true)

func _default_state() -> Dictionary:
	return {
		"version": "1.0.0",
		"resources": {
			"stardust": 0.0,
			"lunar_essence": 0.0,
			"solar_flare": 0.0,
		},
		"upgrades": {
			"stardust": {"telescope": 0, "collector": 0, "siphon": 0},
			"lunar":    {"well": 0, "condenser": 0, "alchemist": 0},
			"solar":    {"scoop": 0, "forge": 0, "reactor": 0},
		},
		"unlocks": {
			"lunar_essence": false,
			"solar_flare": false,
		},
		"stats": {
			"total_stardust": 0.0,
			"total_lunar_essence": 0.0,
			"total_solar_flare": 0.0,
			"spent_stardust": 0.0,
			"spent_lunar_essence": 0.0,
			"spent_solar_flare": 0.0,
			"total_clicks": 0,
			"total_orb_clicks": 0,
		},
		"achievements": [],
		"research": [],
		"prestige": {
			"shards": 0,
			"count": 0,
			"upgrades": [],
		},
	}
