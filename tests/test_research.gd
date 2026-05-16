extends GutTest

func before_each() -> void:
	State.reset_game()

# --- RESEARCH_NODE_MAP ---

func test_all_22_nodes_in_map() -> void:
	assert_eq(Research.RESEARCH_NODE_MAP.size(), 22)

func test_all_node_ids_present() -> void:
	var expected_ids: Array = [
		"root", "stardust_branch", "lunar_branch", "solar_branch",
		"sd_upg_mastery_1", "sd_upg_mastery_2",
		"sd_frugal_1", "sd_frugal_2",
		"sd_momentum_1", "sd_momentum_2",
		"lunar_phase_1", "lunar_phase_2",
		"lunar_economy_1", "lunar_economy_2",
		"lunar_harmony_1", "lunar_harmony_2",
		"solar_intense_1", "solar_intense_2",
		"solar_frugal_1", "solar_frugal_2",
		"solar_cascade_1", "solar_cascade_2",
	]
	for id in expected_ids:
		assert_true(Research.RESEARCH_NODE_MAP.has(id), "Missing node: %s" % id)

# --- get_node_state ---

func test_root_unlockable_on_fresh_state() -> void:
	assert_eq(Research.get_node_state("root"), "unlockable")

func test_stardust_branch_locked_without_root() -> void:
	assert_eq(Research.get_node_state("stardust_branch"), "locked")

func test_stardust_branch_unlockable_with_root() -> void:
	State.game_state.research.append("root")
	assert_eq(Research.get_node_state("stardust_branch"), "unlockable")

func test_node_returns_unlocked_when_in_research_array() -> void:
	State.game_state.research.append("root")
	assert_eq(Research.get_node_state("root"), "unlocked")

func test_second_tier_locked_without_first() -> void:
	State.game_state.research.append("stardust_branch")
	assert_eq(Research.get_node_state("sd_upg_mastery_2"), "locked")

func test_second_tier_unlockable_with_first() -> void:
	State.game_state.research.append("sd_upg_mastery_1")
	assert_eq(Research.get_node_state("sd_upg_mastery_2"), "unlockable")

func test_unknown_node_returns_unlockable_no_prereqs() -> void:
	# A node with no requires and not in research returns "unlockable"
	# (unknown id resolves to empty dict, empty requires array)
	assert_eq(Research.get_node_state("nonexistent_node"), "unlockable")

# --- can_unlock_node ---

func test_cannot_unlock_root_with_zero_stardust() -> void:
	assert_false(Research.can_unlock_node("root"))

func test_can_unlock_root_with_sufficient_stardust() -> void:
	State.game_state.resources.stardust = 500.0
	assert_true(Research.can_unlock_node("root"))

func test_cannot_unlock_when_locked() -> void:
	State.game_state.resources.stardust = 99999.0
	assert_false(Research.can_unlock_node("stardust_branch"))

func test_cannot_unlock_already_unlocked() -> void:
	State.game_state.research.append("root")
	State.game_state.resources.stardust = 99999.0
	assert_false(Research.can_unlock_node("root"))

func test_can_unlock_with_exact_cost() -> void:
	State.game_state.resources.stardust = 2000.0
	State.game_state.research.append("root")
	assert_true(Research.can_unlock_node("stardust_branch"))

# --- get_research_effects ---

func test_effects_default_when_nothing_unlocked() -> void:
	var effects: Dictionary = Research.get_research_effects()
	assert_eq(effects.multipliers.stardust, 1.0)
	assert_eq(effects.multipliers.lunar, 1.0)
	assert_eq(effects.multipliers.solar, 1.0)
	assert_eq(effects.cost_reductions.stardust, 1.0)
	assert_eq(effects.cost_reductions.lunar, 1.0)
	assert_eq(effects.cost_reductions.solar, 1.0)
	assert_eq(effects.click_bonus, 0.0)
	assert_eq(effects.flat_production.stardust, 0.0)
	assert_eq(effects.cascade_chance, 0.0)

func test_multiplier_applied() -> void:
	State.game_state.research.append("sd_upg_mastery_1")
	var effects: Dictionary = Research.get_research_effects()
	assert_eq(effects.multipliers.stardust, 1.5)

func test_multipliers_stack_multiplicatively() -> void:
	State.game_state.research.append("sd_upg_mastery_1")
	State.game_state.research.append("sd_upg_mastery_2")
	var effects: Dictionary = Research.get_research_effects()
	assert_almost_eq(effects.multipliers.stardust, 3.75, 0.0001)  # 1.5 * 2.5

func test_cost_reduction_applied() -> void:
	State.game_state.research.append("sd_frugal_1")
	var effects: Dictionary = Research.get_research_effects()
	assert_almost_eq(effects.cost_reductions.stardust, 0.85, 0.0001)

func test_cost_reductions_stack_multiplicatively() -> void:
	State.game_state.research.append("sd_frugal_1")
	State.game_state.research.append("sd_frugal_2")
	var effects: Dictionary = Research.get_research_effects()
	assert_almost_eq(effects.cost_reductions.stardust, 0.595, 0.0001)  # 0.85 * 0.70

func test_click_bonus_applied() -> void:
	State.game_state.research.append("sd_momentum_1")
	var effects: Dictionary = Research.get_research_effects()
	assert_eq(effects.click_bonus, 3.0)

func test_click_bonuses_stack_additively() -> void:
	State.game_state.research.append("sd_momentum_1")
	State.game_state.research.append("sd_momentum_2")
	var effects: Dictionary = Research.get_research_effects()
	assert_eq(effects.click_bonus, 11.0)  # 3 + 8

func test_flat_production_applied() -> void:
	State.game_state.research.append("lunar_harmony_1")
	var effects: Dictionary = Research.get_research_effects()
	assert_eq(effects.flat_production.stardust, 2.0)

func test_flat_production_stacks_additively() -> void:
	State.game_state.research.append("lunar_harmony_1")
	State.game_state.research.append("lunar_harmony_2")
	var effects: Dictionary = Research.get_research_effects()
	assert_eq(effects.flat_production.stardust, 8.0)  # 2 + 6

func test_cascade_chance_applied() -> void:
	State.game_state.research.append("solar_cascade_1")
	var effects: Dictionary = Research.get_research_effects()
	assert_almost_eq(effects.cascade_chance, 0.05, 0.0001)

func test_cascade_chance_stacks_additively() -> void:
	State.game_state.research.append("solar_cascade_1")
	State.game_state.research.append("solar_cascade_2")
	var effects: Dictionary = Research.get_research_effects()
	assert_almost_eq(effects.cascade_chance, 0.17, 0.0001)  # 0.05 + 0.12

func test_unlock_type_effects_ignored_in_effects() -> void:
	State.game_state.research.append("root")
	State.game_state.research.append("stardust_branch")
	var effects: Dictionary = Research.get_research_effects()
	assert_eq(effects.multipliers.stardust, 1.0)
	assert_eq(effects.click_bonus, 0.0)

func test_effects_from_different_branches_independent() -> void:
	State.game_state.research.append("sd_upg_mastery_1")
	State.game_state.research.append("lunar_phase_1")
	State.game_state.research.append("solar_intense_1")
	var effects: Dictionary = Research.get_research_effects()
	assert_eq(effects.multipliers.stardust, 1.5)
	assert_eq(effects.multipliers.lunar, 1.5)
	assert_eq(effects.multipliers.solar, 1.5)
