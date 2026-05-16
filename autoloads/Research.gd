extends Node

const RESEARCH_NODES: Array = [
	# Root
	{
		"id": "root",
		"name": "Cosmic Gateway",
		"description": "Opens the path to stellar research.",
		"branch": null,
		"sub_branch": null,
		"position": 0,
		"requires": [],
		"cost": {"resource": "stardust", "amount": 500.0},
		"effect": {"type": "unlock", "target": "tree", "value": 1.0},
		"layout": {"x": 560.0, "y": 40.0}
	},
	# Branch Gates
	{
		"id": "stardust_branch",
		"name": "Stardust Branch",
		"description": "Unlocks stardust research paths.",
		"branch": "stardust",
		"sub_branch": null,
		"position": 0,
		"requires": ["root"],
		"cost": {"resource": "stardust", "amount": 2000.0},
		"effect": {"type": "unlock", "target": "stardust_branch", "value": 1.0},
		"layout": {"x": 140.0, "y": 200.0}
	},
	{
		"id": "lunar_branch",
		"name": "Lunar Branch",
		"description": "Unlocks lunar research paths.",
		"branch": "lunar",
		"sub_branch": null,
		"position": 0,
		"requires": ["root"],
		"cost": {"resource": "lunar_essence", "amount": 500.0},
		"effect": {"type": "unlock", "target": "lunar_branch", "value": 1.0},
		"layout": {"x": 540.0, "y": 200.0}
	},
	{
		"id": "solar_branch",
		"name": "Solar Branch",
		"description": "Unlocks solar research paths.",
		"branch": "solar",
		"sub_branch": null,
		"position": 0,
		"requires": ["root"],
		"cost": {"resource": "solar_flare", "amount": 200.0},
		"effect": {"type": "unlock", "target": "solar_branch", "value": 1.0},
		"layout": {"x": 940.0, "y": 200.0}
	},
	# Stardust Sub-branches
	{
		"id": "sd_upg_mastery_1",
		"name": "Upgrade Mastery I",
		"description": "Stardust upgrades produce 1.5× more.",
		"branch": "stardust",
		"sub_branch": "sd_upg_mastery",
		"position": 0,
		"requires": ["stardust_branch"],
		"cost": {"resource": "stardust", "amount": 5000.0},
		"effect": {"type": "multiplier", "target": "stardust", "value": 1.5},
		"layout": {"x": 20.0, "y": 360.0}
	},
	{
		"id": "sd_upg_mastery_2",
		"name": "Upgrade Mastery II",
		"description": "Stardust upgrades produce 2.5× more.",
		"branch": "stardust",
		"sub_branch": "sd_upg_mastery",
		"position": 1,
		"requires": ["sd_upg_mastery_1"],
		"cost": {"resource": "stardust", "amount": 25000.0},
		"effect": {"type": "multiplier", "target": "stardust", "value": 2.5},
		"layout": {"x": 20.0, "y": 520.0}
	},
	{
		"id": "sd_frugal_1",
		"name": "Frugal Gathering I",
		"description": "Stardust upgrades cost 15% less.",
		"branch": "stardust",
		"sub_branch": "sd_frugal",
		"position": 0,
		"requires": ["stardust_branch"],
		"cost": {"resource": "stardust", "amount": 4000.0},
		"effect": {"type": "cost_reduction", "target": "stardust", "value": 0.85},
		"layout": {"x": 150.0, "y": 360.0}
	},
	{
		"id": "sd_frugal_2",
		"name": "Frugal Gathering II",
		"description": "Stardust upgrades cost 30% less.",
		"branch": "stardust",
		"sub_branch": "sd_frugal",
		"position": 1,
		"requires": ["sd_frugal_1"],
		"cost": {"resource": "stardust", "amount": 20000.0},
		"effect": {"type": "cost_reduction", "target": "stardust", "value": 0.70},
		"layout": {"x": 150.0, "y": 520.0}
	},
	{
		"id": "sd_momentum_1",
		"name": "Momentum I",
		"description": "Each gather click yields +3 stardust.",
		"branch": "stardust",
		"sub_branch": "sd_momentum",
		"position": 0,
		"requires": ["stardust_branch"],
		"cost": {"resource": "stardust", "amount": 3000.0},
		"effect": {"type": "click_bonus", "target": "stardust", "value": 3.0},
		"layout": {"x": 280.0, "y": 360.0}
	},
	{
		"id": "sd_momentum_2",
		"name": "Momentum II",
		"description": "Each gather click yields +8 more stardust.",
		"branch": "stardust",
		"sub_branch": "sd_momentum",
		"position": 1,
		"requires": ["sd_momentum_1"],
		"cost": {"resource": "stardust", "amount": 15000.0},
		"effect": {"type": "click_bonus", "target": "stardust", "value": 8.0},
		"layout": {"x": 280.0, "y": 520.0}
	},
	# Lunar Sub-branches
	{
		"id": "lunar_phase_1",
		"name": "Lunar Phase I",
		"description": "Lunar upgrades produce 1.5× more.",
		"branch": "lunar",
		"sub_branch": "lunar_phase",
		"position": 0,
		"requires": ["lunar_branch"],
		"cost": {"resource": "lunar_essence", "amount": 1500.0},
		"effect": {"type": "multiplier", "target": "lunar", "value": 1.5},
		"layout": {"x": 430.0, "y": 360.0}
	},
	{
		"id": "lunar_phase_2",
		"name": "Lunar Phase II",
		"description": "Lunar upgrades produce 2.5× more.",
		"branch": "lunar",
		"sub_branch": "lunar_phase",
		"position": 1,
		"requires": ["lunar_phase_1"],
		"cost": {"resource": "lunar_essence", "amount": 8000.0},
		"effect": {"type": "multiplier", "target": "lunar", "value": 2.5},
		"layout": {"x": 430.0, "y": 520.0}
	},
	{
		"id": "lunar_economy_1",
		"name": "Lunar Economy I",
		"description": "Lunar upgrades cost 15% less.",
		"branch": "lunar",
		"sub_branch": "lunar_economy",
		"position": 0,
		"requires": ["lunar_branch"],
		"cost": {"resource": "lunar_essence", "amount": 1200.0},
		"effect": {"type": "cost_reduction", "target": "lunar", "value": 0.85},
		"layout": {"x": 560.0, "y": 360.0}
	},
	{
		"id": "lunar_economy_2",
		"name": "Lunar Economy II",
		"description": "Lunar upgrades cost 30% less.",
		"branch": "lunar",
		"sub_branch": "lunar_economy",
		"position": 1,
		"requires": ["lunar_economy_1"],
		"cost": {"resource": "lunar_essence", "amount": 6000.0},
		"effect": {"type": "cost_reduction", "target": "lunar", "value": 0.70},
		"layout": {"x": 560.0, "y": 520.0}
	},
	{
		"id": "lunar_harmony_1",
		"name": "Lunar Harmony I",
		"description": "Passively generates +2 stardust per second.",
		"branch": "lunar",
		"sub_branch": "lunar_harmony",
		"position": 0,
		"requires": ["lunar_branch"],
		"cost": {"resource": "lunar_essence", "amount": 2000.0},
		"effect": {"type": "flat", "target": "stardust", "value": 2.0},
		"layout": {"x": 690.0, "y": 360.0}
	},
	{
		"id": "lunar_harmony_2",
		"name": "Lunar Harmony II",
		"description": "Passively generates +6 more stardust per second.",
		"branch": "lunar",
		"sub_branch": "lunar_harmony",
		"position": 1,
		"requires": ["lunar_harmony_1"],
		"cost": {"resource": "lunar_essence", "amount": 10000.0},
		"effect": {"type": "flat", "target": "stardust", "value": 6.0},
		"layout": {"x": 690.0, "y": 520.0}
	},
	# Solar Sub-branches
	{
		"id": "solar_intense_1",
		"name": "Solar Intensity I",
		"description": "Solar upgrades produce 1.5× more.",
		"branch": "solar",
		"sub_branch": "solar_intense",
		"position": 0,
		"requires": ["solar_branch"],
		"cost": {"resource": "solar_flare", "amount": 500.0},
		"effect": {"type": "multiplier", "target": "solar", "value": 1.5},
		"layout": {"x": 840.0, "y": 360.0}
	},
	{
		"id": "solar_intense_2",
		"name": "Solar Intensity II",
		"description": "Solar upgrades produce 2.5× more.",
		"branch": "solar",
		"sub_branch": "solar_intense",
		"position": 1,
		"requires": ["solar_intense_1"],
		"cost": {"resource": "solar_flare", "amount": 2500.0},
		"effect": {"type": "multiplier", "target": "solar", "value": 2.5},
		"layout": {"x": 840.0, "y": 520.0}
	},
	{
		"id": "solar_frugal_1",
		"name": "Solar Frugality I",
		"description": "Solar upgrades cost 15% less.",
		"branch": "solar",
		"sub_branch": "solar_frugal",
		"position": 0,
		"requires": ["solar_branch"],
		"cost": {"resource": "solar_flare", "amount": 400.0},
		"effect": {"type": "cost_reduction", "target": "solar", "value": 0.85},
		"layout": {"x": 970.0, "y": 360.0}
	},
	{
		"id": "solar_frugal_2",
		"name": "Solar Frugality II",
		"description": "Solar upgrades cost 30% less.",
		"branch": "solar",
		"sub_branch": "solar_frugal",
		"position": 1,
		"requires": ["solar_frugal_1"],
		"cost": {"resource": "solar_flare", "amount": 2000.0},
		"effect": {"type": "cost_reduction", "target": "solar", "value": 0.70},
		"layout": {"x": 970.0, "y": 520.0}
	},
	{
		"id": "solar_cascade_1",
		"name": "Radiant Cascade I",
		"description": "5% chance per tick to trigger a Radiant Cascade burst.",
		"branch": "solar",
		"sub_branch": "solar_cascade",
		"position": 0,
		"requires": ["solar_branch"],
		"cost": {"resource": "solar_flare", "amount": 600.0},
		"effect": {"type": "cross_resource", "target": "solar", "value": 0.05},
		"layout": {"x": 1100.0, "y": 360.0}
	},
	{
		"id": "solar_cascade_2",
		"name": "Radiant Cascade II",
		"description": "Increases cascade chance by 12% per tick.",
		"branch": "solar",
		"sub_branch": "solar_cascade",
		"position": 1,
		"requires": ["solar_cascade_1"],
		"cost": {"resource": "solar_flare", "amount": 3000.0},
		"effect": {"type": "cross_resource", "target": "solar", "value": 0.12},
		"layout": {"x": 1100.0, "y": 520.0}
	},
]

var RESEARCH_NODE_MAP: Dictionary = {}

func _ready() -> void:
	for node in RESEARCH_NODES:
		RESEARCH_NODE_MAP[node["id"]] = node

func get_node_state(node_id: String) -> String:
	if State.game_state.research.has(node_id):
		return "unlocked"
	var node: Dictionary = RESEARCH_NODE_MAP.get(node_id, {})
	for req in node.get("requires", []):
		if not State.game_state.research.has(req):
			return "locked"
	return "unlockable"

func can_unlock_node(node_id: String) -> bool:
	if get_node_state(node_id) != "unlockable":
		return false
	var node: Dictionary = RESEARCH_NODE_MAP.get(node_id, {})
	var cost: Dictionary = node.get("cost", {})
	var resource: String = cost.get("resource", "")
	var amount: float = cost.get("amount", 0.0)
	return State.game_state.resources.get(resource, 0.0) >= amount

func get_research_effects() -> Dictionary:
	var effects: Dictionary = {
		"multipliers": {"stardust": 1.0, "lunar": 1.0, "solar": 1.0},
		"cost_reductions": {"stardust": 1.0, "lunar": 1.0, "solar": 1.0},
		"click_bonus": 0.0,
		"flat_production": {"stardust": 0.0, "lunar": 0.0, "solar": 0.0},
		"cascade_chance": 0.0,
	}
	for node_id in State.game_state.research:
		var node: Dictionary = RESEARCH_NODE_MAP.get(node_id, {})
		var effect: Dictionary = node.get("effect", {})
		var etype: String = effect.get("type", "")
		var target: String = effect.get("target", "")
		var value: float = effect.get("value", 0.0)
		match etype:
			"multiplier":
				if effects.multipliers.has(target):
					effects.multipliers[target] *= value
			"cost_reduction":
				if effects.cost_reductions.has(target):
					effects.cost_reductions[target] *= value
			"click_bonus":
				effects.click_bonus += value
			"flat":
				if effects.flat_production.has(target):
					effects.flat_production[target] += value
			"cross_resource":
				effects.cascade_chance += value
	return effects
