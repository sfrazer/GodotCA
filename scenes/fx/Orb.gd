extends Control

const _AWARD_BASE := 10
const _AWARD_RANGE := 41

@onready var _spawn_timer: Timer = $SpawnTimer

var _velocity: Vector2 = Vector2.ZERO
var _active: bool = false

func _ready() -> void:
	visible = false
	_spawn_timer.timeout.connect(_on_spawn_timer)
	_spawn_timer.wait_time = 60.0
	_spawn_timer.start()

func _process(_delta: float) -> void:
	if not _active:
		return
	var vp := get_viewport_rect().size
	position += _velocity
	if position.x < 0 or position.x > vp.x - size.x:
		_velocity.x = -_velocity.x
		position.x = clamp(position.x, 0, vp.x - size.x)
	if position.y < 0 or position.y > vp.y - size.y:
		_velocity.y = -_velocity.y
		position.y = clamp(position.y, 0, vp.y - size.y)

func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb := event as InputEventMouseButton
	if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
		var resource := _highest_unlocked_resource()
		var amount := float(_AWARD_BASE + randi() % _AWARD_RANGE)
		State.add_resource(resource, amount)
		State.game_state.stats.total_orb_clicks += 1
		_despawn()

func _spawn() -> void:
	var vp := get_viewport_rect().size
	position = Vector2(randf_range(0, vp.x - size.x), randf_range(0, vp.y - size.y))
	_velocity = Vector2(
		(0.1 + randf() * 0.4) * (1.0 if randf() > 0.5 else -1.0),
		(0.1 + randf() * 0.4) * (1.0 if randf() > 0.5 else -1.0)
	)
	visible = true
	_active = true

func _despawn() -> void:
	_active = false
	visible = false
	_spawn_timer.wait_time = randf_range(60.0, 600.0)
	_spawn_timer.start()

func _on_spawn_timer() -> void:
	_spawn()

func _highest_unlocked_resource() -> String:
	if State.game_state.unlocks.solar_flare:
		return "solar_flare"
	if State.game_state.unlocks.lunar_essence:
		return "lunar_essence"
	return "stardust"
