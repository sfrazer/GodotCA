extends Control

const STARDUST_UPGRADES: Array = ["telescope", "collector", "siphon"]
const LUNAR_UPGRADES: Array = ["well", "condenser", "alchemist"]
const SOLAR_UPGRADES: Array = ["scoop", "forge", "reactor"]

const BUY_BUTTON_SCENE: PackedScene = preload("res://scenes/widgets/BuyButton.tscn")

@onready var _stardust_section: VBoxContainer = $ScrollContainer/Content/StardustSection
@onready var _stardust_rate: Label = $ScrollContainer/Content/StardustSection/StardustHeader/StardustRate
@onready var _stardust_upgrades: HBoxContainer = $ScrollContainer/Content/StardustSection/StardustUpgrades
@onready var _lunar_section: VBoxContainer = $ScrollContainer/Content/LunarSection
@onready var _lunar_rate: Label = $ScrollContainer/Content/LunarSection/LunarHeader/LunarRate
@onready var _lunar_upgrades: HBoxContainer = $ScrollContainer/Content/LunarSection/LunarUpgrades
@onready var _solar_section: VBoxContainer = $ScrollContainer/Content/SolarSection
@onready var _solar_rate: Label = $ScrollContainer/Content/SolarSection/SolarHeader/SolarRate
@onready var _solar_upgrades: HBoxContainer = $ScrollContainer/Content/SolarSection/SolarUpgrades

var _buy_buttons: Array = []

func _ready() -> void:
	State.unlock_threshold_reached.connect(_on_unlock_threshold_reached)
	State.prestige_reset_complete.connect(render_shop)
	render_shop()

func _process(_delta: float) -> void:
	update_shop()

func render_shop() -> void:
	_buy_buttons.clear()
	_clear_upgrades(_stardust_upgrades)
	_clear_upgrades(_lunar_upgrades)
	_clear_upgrades(_solar_upgrades)
	for uname in STARDUST_UPGRADES:
		_add_buy_button(_stardust_upgrades, uname)
	for uname in LUNAR_UPGRADES:
		_add_buy_button(_lunar_upgrades, uname)
	for uname in SOLAR_UPGRADES:
		_add_buy_button(_solar_upgrades, uname)

func update_shop() -> void:
	var rates: Dictionary = CA.get_production_rates()
	_stardust_rate.text = Util.fmt_rate(rates.stardust)
	if State.game_state.unlocks.lunar_essence:
		_lunar_rate.text = Util.fmt_rate(rates.lunar_essence)
	if State.game_state.unlocks.solar_flare:
		_solar_rate.text = Util.fmt_rate(rates.solar_flare)
	for btn in _buy_buttons:
		btn.refresh()

func try_buy_upgrade(upgrade_name: String) -> void:
	var cost: int = CA.get_upgrade_cost(upgrade_name)
	var resource: String = CA.UPGRADE_RESOURCE.get(upgrade_name, "stardust")
	if State.spend_resource(resource, float(cost)):
		var group: String = CA.UPGRADE_GROUP.get(upgrade_name, "stardust")
		State.game_state.upgrades[group][upgrade_name] += 1

func _on_unlock_threshold_reached(resource_name: String) -> void:
	match resource_name:
		"lunar_essence": _lunar_section.visible = true
		"solar_flare":   _solar_section.visible = true

func _add_buy_button(container: HBoxContainer, upgrade_name: String) -> void:
	var btn: Button = BUY_BUTTON_SCENE.instantiate()
	container.add_child(btn)
	btn.call("setup", upgrade_name)
	btn.pressed.connect(try_buy_upgrade.bind(upgrade_name))
	_buy_buttons.append(btn)

func _clear_upgrades(container: HBoxContainer) -> void:
	for child in container.get_children():
		child.queue_free()
