extends Node2D

const _OVERLAY_NAMES: Array = ["ResearchTree", "Achievements", "Prestige"]
const _TOAST_SCENE: PackedScene = preload("res://scenes/widgets/Toast.tscn")
const _FLOAT_TEXT_SCENE: PackedScene = preload("res://scenes/widgets/FloatText.tscn")

func _ready() -> void:
	$GameTick.timeout.connect(_on_game_tick)

func _on_game_tick() -> void:
	CA.process_tick(0.1)

func show_overlay(which: String) -> void:
	for oname in _OVERLAY_NAMES:
		var node := get_node_or_null(oname)
		if node:
			node.visible = false
	if not which.is_empty():
		var target := get_node_or_null(which)
		if target:
			target.visible = true

func spawn_toast(message: String) -> void:
	var toast := _TOAST_SCENE.instantiate()
	$ToastLayer/ToastStack.add_child(toast)
	toast.call("setup", message)

func spawn_float_text(display_text: String, screen_pos: Vector2) -> void:
	var ft := _FLOAT_TEXT_SCENE.instantiate()
	$HUDLayer.add_child(ft)
	ft.call("setup", display_text, screen_pos)
