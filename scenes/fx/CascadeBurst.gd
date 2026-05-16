extends Node2D

@onready var _particles: CPUParticles2D = $Particles

func _process(_delta: float) -> void:
	if not State.cascade_fired:
		return
	State.cascade_fired = false
	var solar := get_node_or_null("/root/Main/HUDLayer/HUD/TopPanel/Row/Resources/Solar")
	if solar is Control:
		global_position = (solar as Control).get_global_rect().get_center()
	else:
		global_position = get_viewport_rect().size * Vector2(0.85, 0.05)
	_particles.restart()
