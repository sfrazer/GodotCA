extends CanvasLayer

const ACHIEVEMENTS: Array = [
	{"id": "first_spark",         "name": "First Spark",          "description": "Gather stardust for the first time."},
	{"id": "stardust_1k",         "name": "Stardust Hoarder",     "description": "Accumulate 1,000 total stardust."},
	{"id": "stardust_1m",         "name": "Star Forger",          "description": "Accumulate 1,000,000 total stardust."},
	{"id": "lunar_first",         "name": "Moongazer",            "description": "Unlock Lunar Essence."},
	{"id": "lunar_1k",            "name": "Lunar Scholar",        "description": "Accumulate 1,000 total lunar essence."},
	{"id": "solar_first",         "name": "Sun Chaser",           "description": "Unlock Solar Flare."},
	{"id": "solar_1k",            "name": "Solar Harvester",      "description": "Accumulate 1,000 total solar flare."},
	{"id": "first_research",      "name": "Inquisitive Mind",     "description": "Unlock your first research node."},
	{"id": "all_research",        "name": "Master Researcher",    "description": "Unlock all 22 research nodes."},
	{"id": "orb_click",           "name": "Lucky Find",           "description": "Click the mysterious orb."},
	{"id": "first_prestige",      "name": "Cosmic Rebirth",       "description": "Complete your first Cosmic Rebirth."},
	{"id": "prestige_3_upgrades", "name": "Seasoned Traveler",    "description": "Own 3 or more prestige upgrades."},
]

@onready var _grid: GridContainer = $Root/Panel/VBox/ScrollContainer/Grid
@onready var _close_btn: Button = $Root/Panel/VBox/TitleBar/CloseButton

var _needs_render: bool = true
var _was_visible: bool = false

func _ready() -> void:
	_close_btn.pressed.connect(_on_close_pressed)
	State.resource_added.connect(_on_resource_added)
	State.research_unlocked.connect(_on_research_unlocked)
	State.prestige_reset_complete.connect(_on_prestige_reset)

func _process(_delta: float) -> void:
	if visible and not _was_visible:
		_needs_render = true
	_was_visible = visible
	if not visible:
		return
	if _needs_render:
		render_achievements()

func render_achievements() -> void:
	_needs_render = false
	for child in _grid.get_children():
		child.queue_free()
	for ach in ACHIEVEMENTS:
		_add_achievement_panel(ach)

func _add_achievement_panel(ach: Dictionary) -> void:
	var panel := PanelContainer.new()
	var vbox := VBoxContainer.new()
	var name_label := Label.new()
	var desc_label := Label.new()
	name_label.text = ach["name"]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.text = ach["description"]
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.custom_minimum_size = Vector2(160, 0)
	panel.custom_minimum_size = Vector2(180, 70)
	var unlocked: bool = ach["id"] in State.game_state.achievements
	panel.modulate = Color(1.0, 0.843, 0.0) if unlocked else Color(0.5, 0.5, 0.5)
	vbox.add_child(name_label)
	vbox.add_child(desc_label)
	panel.add_child(vbox)
	_grid.add_child(panel)

func _check_achievements() -> void:
	var stats: Dictionary = State.game_state.stats
	var unlocks: Dictionary = State.game_state.unlocks
	var research: Array = State.game_state.research
	var prestige: Dictionary = State.game_state.prestige
	var prestige_upgrades: Array = prestige.get("upgrades", [])
	_try_unlock("first_spark",         stats.get("total_clicks", 0) >= 1)
	_try_unlock("stardust_1k",         stats.get("total_stardust", 0.0) >= 1000.0)
	_try_unlock("stardust_1m",         stats.get("total_stardust", 0.0) >= 1000000.0)
	_try_unlock("lunar_first",         unlocks.get("lunar_essence", false))
	_try_unlock("lunar_1k",            stats.get("total_lunar_essence", 0.0) >= 1000.0)
	_try_unlock("solar_first",         unlocks.get("solar_flare", false))
	_try_unlock("solar_1k",            stats.get("total_solar_flare", 0.0) >= 1000.0)
	_try_unlock("first_research",      research.size() >= 1)
	_try_unlock("all_research",        research.size() >= 22)
	_try_unlock("orb_click",           stats.get("total_orb_clicks", 0) >= 1)
	_try_unlock("first_prestige",      prestige.get("count", 0) >= 1)
	_try_unlock("prestige_3_upgrades", prestige_upgrades.size() >= 3)

func _try_unlock(ach_id: String, condition: bool) -> void:
	if not condition or ach_id in State.game_state.achievements:
		return
	State.game_state.achievements.append(ach_id)
	_needs_render = true
	var ach_name := ""
	for a in ACHIEVEMENTS:
		if a["id"] == ach_id:
			ach_name = a["name"]
			break
	get_node("/root/Main").spawn_toast("Achievement: %s" % ach_name)

func _on_resource_added(_resource: String, _amount: float) -> void:
	_check_achievements()

func _on_research_unlocked(_node_id: String) -> void:
	_check_achievements()

func _on_prestige_reset() -> void:
	_needs_render = true

func _on_close_pressed() -> void:
	get_node("/root/Main").show_overlay("")
