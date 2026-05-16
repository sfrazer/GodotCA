extends CanvasLayer

const _NODE_BTN_SIZE := Vector2(120, 70)
const _COLOR_UNLOCKED := Color(1.0, 0.843, 0.0, 1.0)
const _COLOR_UNLOCKABLE := Color(1.0, 1.0, 1.0, 1.0)
const _COLOR_LOCKED := Color(0.5, 0.5, 0.5, 1.0)
const _EDGE_UNLOCKED := Color(1.0, 0.843, 0.0, 0.6)
const _EDGE_LOCKED := Color(0.5, 0.5, 0.5, 0.4)

@onready var _tree_canvas: Control = $Root/Panel/VBox/ScrollContainer/TreeCanvas
@onready var _close_btn: Button = $Root/Panel/VBox/TitleBar/CloseButton
@onready var _tooltip: PanelContainer = $Root/Tooltip
@onready var _tooltip_name: Label = $Root/Tooltip/TooltipVBox/TooltipName
@onready var _tooltip_desc: Label = $Root/Tooltip/TooltipVBox/TooltipDesc
@onready var _tooltip_cost: Label = $Root/Tooltip/TooltipVBox/TooltipCost

var _rendered: bool = false
var _node_buttons: Dictionary = {}
var _edges: Array = []
var _hovered_node_id: String = ""

func _ready() -> void:
	_close_btn.pressed.connect(_on_close_pressed)
	State.prestige_reset_complete.connect(_on_prestige_reset)

func _process(_delta: float) -> void:
	if not visible:
		return
	if not _rendered:
		render_research_tree()
	refresh_node_states()
	_update_tooltip()

func render_research_tree() -> void:
	_rendered = true
	_node_buttons.clear()
	_edges.clear()
	for child in _tree_canvas.get_children():
		child.queue_free()

	# Edges drawn first so they appear behind buttons
	for node_data in Research.RESEARCH_NODES:
		var node_id: String = node_data["id"]
		var layout: Dictionary = node_data["layout"]
		var from_center := Vector2(layout["x"] + _NODE_BTN_SIZE.x * 0.5, layout["y"] + _NODE_BTN_SIZE.y * 0.5)
		for req_id in node_data["requires"]:
			var req_data: Dictionary = Research.RESEARCH_NODE_MAP.get(req_id, {})
			if req_data.is_empty():
				continue
			var req_layout: Dictionary = req_data["layout"]
			var to_center := Vector2(req_layout["x"] + _NODE_BTN_SIZE.x * 0.5, req_layout["y"] + _NODE_BTN_SIZE.y * 0.5)
			var line := Line2D.new()
			line.width = 2.0
			line.add_point(to_center)
			line.add_point(from_center)
			_tree_canvas.add_child(line)
			_edges.append({"line": line, "from_id": node_id, "to_id": req_id})

	for node_data in Research.RESEARCH_NODES:
		var node_id: String = node_data["id"]
		var layout: Dictionary = node_data["layout"]
		var btn := Button.new()
		btn.custom_minimum_size = _NODE_BTN_SIZE
		btn.size = _NODE_BTN_SIZE
		btn.position = Vector2(layout["x"], layout["y"])
		btn.text = node_data["name"]
		btn.clip_text = true
		btn.mouse_entered.connect(_on_node_hovered.bind(node_id))
		btn.mouse_exited.connect(_on_node_unhovered)
		btn.pressed.connect(_try_unlock_node.bind(node_id))
		_tree_canvas.add_child(btn)
		_node_buttons[node_id] = btn

func refresh_node_states() -> void:
	for node_id in _node_buttons:
		var btn: Button = _node_buttons[node_id]
		var state: String = Research.get_node_state(node_id)
		match state:
			"unlocked":
				btn.modulate = _COLOR_UNLOCKED
				btn.disabled = true
			"unlockable":
				btn.modulate = _COLOR_UNLOCKABLE
				btn.disabled = false
			_:
				btn.modulate = _COLOR_LOCKED
				btn.disabled = true

	for edge_data in _edges:
		var line: Line2D = edge_data["line"]
		var from_state: String = Research.get_node_state(edge_data["from_id"])
		var to_state: String = Research.get_node_state(edge_data["to_id"])
		line.default_color = _EDGE_UNLOCKED if from_state == "unlocked" and to_state == "unlocked" else _EDGE_LOCKED

func _try_unlock_node(node_id: String) -> void:
	if not Research.can_unlock_node(node_id):
		return
	var node_data: Dictionary = Research.RESEARCH_NODE_MAP.get(node_id, {})
	var cost: Dictionary = node_data.get("cost", {})
	var resource: String = cost.get("resource", "stardust")
	var amount: float = cost.get("amount", 0.0)
	if State.spend_resource(resource, amount):
		State.unlock_research(node_id)

func _on_node_hovered(node_id: String) -> void:
	_hovered_node_id = node_id

func _on_node_unhovered() -> void:
	_hovered_node_id = ""

func _update_tooltip() -> void:
	if _hovered_node_id.is_empty():
		_tooltip.visible = false
		return
	var node_data: Dictionary = Research.RESEARCH_NODE_MAP.get(_hovered_node_id, {})
	if node_data.is_empty():
		_tooltip.visible = false
		return
	var cost: Dictionary = node_data.get("cost", {})
	var resource: String = cost.get("resource", "stardust")
	var amount: float = cost.get("amount", 0.0)
	_tooltip_name.text = node_data.get("name", "")
	_tooltip_desc.text = node_data.get("description", "")
	_tooltip_cost.text = "Cost: %s %s" % [Util.fmt(amount), resource.replace("_", " ").capitalize()]
	_tooltip.position = get_viewport().get_mouse_position() + Vector2(12, 12)
	_tooltip.visible = true

func _on_close_pressed() -> void:
	get_node("/root/Main").show_overlay("")

func _on_prestige_reset() -> void:
	_node_buttons.clear()
	_edges.clear()
	_rendered = false
	for child in _tree_canvas.get_children():
		child.queue_free()
	visible = false
