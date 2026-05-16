extends Node2D

const _STAR_COUNT := 160

var _stars: Array = []
var _bg_color: Color = Color("1a0040")
var _first_frame: bool = true

func _ready() -> void:
	_stars.resize(_STAR_COUNT)
	for i in _STAR_COUNT:
		_stars[i] = {"angle": randf() * TAU, "r": randf() * 200.0, "prev_r": randf() * 200.0}

func _process(delta: float) -> void:
	delta = min(delta, 0.1)
	var vp := get_viewport_rect().size
	if vp.x == 0:
		return
	var max_r: float = vp.length() * 0.5 + 50.0
	var res: Dictionary = State.game_state.resources
	var total_res: float = res.get("stardust", 0.0) + res.get("lunar_essence", 0.0) + res.get("solar_flare", 0.0)
	var global_speed: float = 1.0 + log(1.0 + total_res) / log(10.0) * 0.6

	for star in _stars:
		star.prev_r = star.r
		star.r += (10.0 + star.r) * global_speed * delta
		if star.r > max_r:
			star.angle = randf() * TAU
			star.r = randf() * 5.0
			star.prev_r = star.r

	var target_color: Color
	if State.game_state.unlocks.solar_flare:
		target_color = Color("1a0800")
	elif State.game_state.unlocks.lunar_essence:
		target_color = Color("001a40")
	else:
		target_color = Color("1a0040")

	if _first_frame:
		_bg_color = target_color
		_first_frame = false
	else:
		_bg_color = _bg_color.lerp(target_color, 1.0 - exp(-1.15 * delta))

	queue_redraw()

func _draw() -> void:
	var vp := get_viewport_rect().size
	if vp.x == 0:
		return
	var center := vp * 0.5
	var max_r := vp.length() * 0.5 + 50.0

	draw_rect(Rect2(Vector2.ZERO, vp), _bg_color)

	for star in _stars:
		if star.prev_r <= 0.0:
			continue
		var t: float = star.r / max_r
		var alpha: float = 0.3 + 0.7 * t
		var direction := Vector2(cos(star.angle as float), sin(star.angle as float))
		var from: Vector2 = center + direction * (star.prev_r as float)
		var to: Vector2 = center + direction * (star.r as float)
		draw_line(from, to, Color(1.0, 1.0, 1.0, alpha), max(1.0, t * 2.0))
