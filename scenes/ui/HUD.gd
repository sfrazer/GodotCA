extends Control

@onready var _stardust_section: VBoxContainer = $TopPanel/Row/Resources/Stardust
@onready var _stardust_amount: Label = $TopPanel/Row/Resources/Stardust/StardustAmount
@onready var _stardust_rate: Label = $TopPanel/Row/Resources/Stardust/StardustRate
@onready var _lunar_section: VBoxContainer = $TopPanel/Row/Resources/Lunar
@onready var _lunar_amount: Label = $TopPanel/Row/Resources/Lunar/LunarAmount
@onready var _lunar_rate: Label = $TopPanel/Row/Resources/Lunar/LunarRate
@onready var _solar_section: VBoxContainer = $TopPanel/Row/Resources/Solar
@onready var _solar_amount: Label = $TopPanel/Row/Resources/Solar/SolarAmount
@onready var _solar_rate: Label = $TopPanel/Row/Resources/Solar/SolarRate
@onready var _gather_button: Button = $TopPanel/Row/Actions/GatherButton
@onready var _research_button: Button = $TopPanel/Row/Actions/NavRow/ResearchButton
@onready var _achievements_button: Button = $TopPanel/Row/Actions/NavRow/AchievementsButton
@onready var _prestige_button: Button = $TopPanel/Row/Actions/NavRow/PrestigeButton

var _main: Node2D

func _ready() -> void:
	_main = get_node("/root/Main")
	State.unlock_threshold_reached.connect(_on_unlock_threshold_reached)
	State.prestige_reset_complete.connect(_on_prestige_reset_complete)
	_gather_button.pressed.connect(_on_gather_pressed)
	_research_button.pressed.connect(_on_research_pressed)
	_achievements_button.pressed.connect(_on_achievements_pressed)
	_prestige_button.pressed.connect(_on_prestige_pressed)

func _process(_delta: float) -> void:
	update_hud()

func update_hud() -> void:
	var res: Dictionary = State.game_state.resources
	var rates: Dictionary = CA.get_production_rates()

	_stardust_amount.text = Util.fmt(res.stardust)
	_stardust_rate.text = Util.fmt_rate(rates.stardust)

	if State.game_state.unlocks.lunar_essence:
		_lunar_amount.text = Util.fmt(res.lunar_essence)
		_lunar_rate.text = Util.fmt_rate(rates.lunar_essence)

	if State.game_state.unlocks.solar_flare:
		_solar_amount.text = Util.fmt(res.solar_flare)
		_solar_rate.text = Util.fmt_rate(rates.solar_flare)

	_prestige_button.visible = State.get_prestige_shard_gain() >= 1

	# Gold tint on Research button when any node is affordable
	var has_affordable := false
	for node_id in Research.RESEARCH_NODE_MAP:
		if Research.can_unlock_node(node_id):
			has_affordable = true
			break
	_research_button.modulate = Color(1.0, 0.84, 0.0) if has_affordable else Color.WHITE

func _on_unlock_threshold_reached(resource_name: String) -> void:
	match resource_name:
		"lunar_essence": _lunar_section.visible = true
		"solar_flare":   _solar_section.visible = true

func _on_prestige_reset_complete() -> void:
	_lunar_section.visible = false
	_solar_section.visible = false

func _on_gather_pressed() -> void:
	var amount := CA.get_click_amount()
	State.add_resource("stardust", amount)
	State.game_state.stats.total_clicks += 1
	var pos := _gather_button.get_global_rect().get_center()
	_main.spawn_float_text("+%s Stardust" % Util.fmt(amount), pos)

func _on_research_pressed() -> void:
	_main.show_overlay("ResearchTree")

func _on_achievements_pressed() -> void:
	_main.show_overlay("Achievements")

func _on_prestige_pressed() -> void:
	_main.show_overlay("Prestige")
