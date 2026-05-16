extends CanvasLayer

@onready var _shard_label: Label = $Root/Panel/VBox/Stats/ShardLabel
@onready var _mult_label: Label = $Root/Panel/VBox/Stats/MultiplierLabel
@onready var _preview_label: Label = $Root/Panel/VBox/Stats/PreviewLabel
@onready var _upgrades_grid: GridContainer = $Root/Panel/VBox/UpgradesSection/UpgradesGrid
@onready var _rebirth_btn: Button = $Root/Panel/VBox/RebirthButton
@onready var _close_btn: Button = $Root/Panel/VBox/TitleBar/CloseButton

var _needs_render: bool = true
var _was_visible: bool = false

func _ready() -> void:
	_close_btn.pressed.connect(_on_close_pressed)
	_rebirth_btn.pressed.connect(_on_rebirth_pressed)
	State.prestige_reset_complete.connect(_on_prestige_reset)

func _process(_delta: float) -> void:
	if visible and not _was_visible:
		_needs_render = true
	_was_visible = visible
	if not visible:
		return
	update_prestige_stats()
	if _needs_render:
		render_prestige_overlay()

func update_prestige_stats() -> void:
	var prestige: Dictionary = State.game_state.prestige
	var shards: int = prestige.get("shards", 0)
	var gain: int = State.get_prestige_shard_gain()
	var mult: float = State.get_prestige_multiplier()
	_shard_label.text = "Shards: %d" % shards
	_mult_label.text = "Multiplier: x%.2f" % mult
	_preview_label.text = "Rebirth gain: +%d shards" % gain
	_rebirth_btn.visible = gain >= 1
	_rebirth_btn.modulate = Color(0.8, 0.4, 1.0) if gain >= 1 else Color.WHITE

func render_prestige_overlay() -> void:
	_needs_render = false
	for child in _upgrades_grid.get_children():
		child.queue_free()
	for upgrade in CA.PRESTIGE_UPGRADES:
		_add_upgrade_button(upgrade)

func _add_upgrade_button(upgrade: Dictionary) -> void:
	var upgrade_id: String = upgrade["id"]
	var prestige: Dictionary = State.game_state.prestige
	var owned_upgrades: Array = prestige.get("upgrades", [])
	var already_owned: bool = upgrade_id in owned_upgrades
	var cost: int = upgrade["cost"]
	var can_afford: bool = prestige.get("shards", 0) >= cost
	var btn := Button.new()
	btn.text = "%s\n%d shards\n%s" % [upgrade["name"], cost, upgrade["description"]]
	btn.custom_minimum_size = Vector2(180, 90)
	btn.disabled = already_owned or not can_afford
	if already_owned:
		btn.modulate = Color(1.0, 0.843, 0.0)
	btn.pressed.connect(_try_buy_prestige_upgrade.bind(upgrade_id))
	_upgrades_grid.add_child(btn)

func _try_buy_prestige_upgrade(upgrade_id: String) -> void:
	var prestige: Dictionary = State.game_state.prestige
	var owned_upgrades: Array = prestige.get("upgrades", [])
	if upgrade_id in owned_upgrades:
		return
	var cost: int = 0
	for u in CA.PRESTIGE_UPGRADES:
		if u["id"] == upgrade_id:
			cost = u["cost"]
			break
	if prestige.get("shards", 0) < cost:
		return
	prestige["shards"] = (prestige["shards"] as int) - cost
	owned_upgrades.append(upgrade_id)
	prestige["upgrades"] = owned_upgrades
	call_deferred("render_prestige_overlay")

func _on_rebirth_pressed() -> void:
	State.prestige_reset()

func _on_close_pressed() -> void:
	get_node("/root/Main").show_overlay("")

func _on_prestige_reset() -> void:
	_needs_render = true
	visible = false
