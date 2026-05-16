extends Control

const _SIZE := Vector2(220, 140)
const _DOT_RADIUS := 4.0
const _COLORS := {
	"stardust": Color(1.0, 0.843, 0.0),
	"lunar":    Color(0.494, 0.722, 0.969),
	"solar":    Color(1.0, 0.624, 0.263),
}
const _UPGRADES_PER_GROUP: Dictionary = {
	"stardust": ["telescope", "collector", "siphon"],
	"lunar":    ["well", "condenser", "alchemist"],
	"solar":    ["scoop", "forge", "reactor"],
}

var _dots: Array = []
var _prev_counts: Dictionary = {}

func _ready() -> void:
	custom_minimum_size = _SIZE
	State.prestige_reset_complete.connect(_on_prestige_reset)

func _process(delta: float) -> void:
	delta = min(delta, 0.1)
	_sync_dots()
	for dot in _dots:
		dot.pos += dot.vel
		if dot.pos.x < _DOT_RADIUS or dot.pos.x > _SIZE.x - _DOT_RADIUS:
			dot.vel.x = -dot.vel.x
			dot.pos.x = clamp(dot.pos.x, _DOT_RADIUS, _SIZE.x - _DOT_RADIUS)
		if dot.pos.y < _DOT_RADIUS or dot.pos.y > _SIZE.y - _DOT_RADIUS:
			dot.vel.y = -dot.vel.y
			dot.pos.y = clamp(dot.pos.y, _DOT_RADIUS, _SIZE.y - _DOT_RADIUS)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _SIZE), Color(0, 0, 0, 0.5))
	for dot in _dots:
		draw_circle(dot.pos, _DOT_RADIUS, dot.color)

func _sync_dots() -> void:
	for group in _UPGRADES_PER_GROUP:
		for uname in _UPGRADES_PER_GROUP[group]:
			var count: int = State.game_state.upgrades.get(group, {}).get(uname, 0)
			var prev: int = _prev_counts.get(uname, 0)
			if count > prev:
				for _i in count - prev:
					_add_dot(group)
			_prev_counts[uname] = count

func _add_dot(group: String) -> void:
	var speed := randf_range(0.5, 1.5)
	var angle := randf() * TAU
	_dots.append({
		"pos": Vector2(randf_range(_DOT_RADIUS, _SIZE.x - _DOT_RADIUS), randf_range(_DOT_RADIUS, _SIZE.y - _DOT_RADIUS)),
		"vel": Vector2(cos(angle), sin(angle)) * speed,
		"color": _COLORS.get(group, Color.WHITE),
	})

func _on_prestige_reset() -> void:
	_dots.clear()
	_prev_counts.clear()
