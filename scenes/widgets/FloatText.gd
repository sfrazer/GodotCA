extends Label

func setup(display_text: String, screen_pos: Vector2) -> void:
	text = display_text
	position = screen_pos
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "position:y", screen_pos.y - 60.0, 1.0)
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	tween.chain().tween_callback(queue_free)
