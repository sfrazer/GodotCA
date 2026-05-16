extends Node

const PRESTIGE_UPGRADES: Array = [
	{"id": "starter_stardust", "name": "Stardust Cache",    "cost": 3, "description": "Begin each run with 500 Stardust."},
	{"id": "quick_gather",     "name": "Practiced Hands",   "cost": 3, "description": "+2 stardust per gather click."},
	{"id": "ancient_memory",   "name": "Ancient Memory",    "cost": 5, "description": "Begin each run with root research unlocked."},
	{"id": "moongate",         "name": "Moongate",          "cost": 5, "description": "Lunar Essence unlocks at 750 Stardust."},
	{"id": "sun_door",         "name": "Sun Door",          "cost": 7, "description": "Solar Flare unlocks at 750 Lunar Essence."},
	{"id": "frugal_universe",  "name": "Frugal Universe",   "cost": 8, "description": "All upgrade costs permanently ×0.80."},
]

const UPGRADE_BASE_RATES: Dictionary = {
	"telescope": 1.0,  "collector": 5.0,  "siphon": 10.0,
	"well":      1.0,  "condenser": 5.0,  "alchemist": 10.0,
	"scoop":     1.0,  "forge":     5.0,  "reactor":   10.0,
}

const UPGRADE_BASE_COSTS: Dictionary = {
	"telescope": 10,  "collector": 100,  "siphon": 1000,
	"well":      10,  "condenser": 100,  "alchemist": 1000,
	"scoop":     10,  "forge":     100,  "reactor":   1000,
}

# Maps upgrade name → resource key in game_state (used for cost spending and production)
const UPGRADE_RESOURCE: Dictionary = {
	"telescope": "stardust",      "collector": "stardust",      "siphon": "stardust",
	"well":      "lunar_essence", "condenser": "lunar_essence", "alchemist": "lunar_essence",
	"scoop":     "solar_flare",   "forge":     "solar_flare",   "reactor":   "solar_flare",
}

# Maps upgrade name → group key in research effects ("stardust", "lunar", "solar")
const UPGRADE_GROUP: Dictionary = {
	"telescope": "stardust", "collector": "stardust", "siphon": "stardust",
	"well":      "lunar",    "condenser": "lunar",    "alchemist": "lunar",
	"scoop":     "solar",    "forge":     "solar",    "reactor":   "solar",
}

# Base auto-generation rates for resources once unlocked (separate from upgrades)
const RESOURCE_BASE_RATES: Dictionary = {
	"lunar_essence": 1.0,
	"solar_flare":   1.0,
}

# Maps research group → full resource key
const _GROUP_TO_RESOURCE: Dictionary = {
	"stardust": "stardust",
	"lunar":    "lunar_essence",
	"solar":    "solar_flare",
}

func get_upgrade_cost(upgrade_name: String) -> int:
	var base_cost: int = UPGRADE_BASE_COSTS.get(upgrade_name, 0)
	var group: String = UPGRADE_GROUP.get(upgrade_name, "stardust")
	var owned: int = _get_owned(upgrade_name)
	var effects: Dictionary = Research.get_research_effects()
	var cost_reduction: float = effects.cost_reductions.get(group, 1.0)
	var prestige_discount: float = 0.80 if "frugal_universe" in State.game_state.prestige.upgrades else 1.0
	return ceili(base_cost * pow(1.15, owned) * cost_reduction * prestige_discount)

func get_click_amount() -> float:
	var effects: Dictionary = Research.get_research_effects()
	var bonus: float = effects.click_bonus
	if "quick_gather" in State.game_state.prestige.upgrades:
		bonus += 2.0
	return 1.0 + bonus

func get_production_rates() -> Dictionary:
	var effects: Dictionary = Research.get_research_effects()
	var prestige_mult: float = State.get_prestige_multiplier()
	var rates: Dictionary = {"stardust": 0.0, "lunar_essence": 0.0, "solar_flare": 0.0}

	# Upgrade-based production
	for upgrade_name in UPGRADE_BASE_RATES:
		var owned: int = _get_owned(upgrade_name)
		if owned <= 0:
			continue
		var group: String = UPGRADE_GROUP[upgrade_name]
		var resource: String = _GROUP_TO_RESOURCE[group]
		var research_mult: float = effects.multipliers.get(group, 1.0)
		rates[resource] += UPGRADE_BASE_RATES[upgrade_name] * owned * research_mult

	# Base auto-generation for unlocked resources
	if State.game_state.unlocks.lunar_essence:
		rates.lunar_essence += RESOURCE_BASE_RATES.get("lunar_essence", 0.0)
	if State.game_state.unlocks.solar_flare:
		rates.solar_flare += RESOURCE_BASE_RATES.get("solar_flare", 0.0)

	# Flat research bonuses (applied before prestige mult)
	for resource in effects.flat_production:
		if resource in rates:
			rates[resource] += effects.flat_production[resource]

	# Prestige multiplier applied last to all production
	for resource in rates:
		rates[resource] *= prestige_mult

	return rates

func process_tick(dt: float) -> void:
	var rates: Dictionary = get_production_rates()
	for resource in rates:
		var amount: float = rates[resource] * dt
		if amount > 0.0:
			State.add_resource(resource, amount)

	# Radiant Cascade roll
	var effects: Dictionary = Research.get_research_effects()
	if effects.cascade_chance > 0.0 and not State.cascade_fired:
		if randf() < effects.cascade_chance:
			State.cascade_fired = true

func _get_owned(upgrade_name: String) -> int:
	var group: String = UPGRADE_GROUP.get(upgrade_name, "stardust")
	return State.game_state.upgrades.get(group, {}).get(upgrade_name, 0)
