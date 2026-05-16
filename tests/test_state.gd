extends GutTest

func before_each() -> void:
	State.reset_game()

func after_each() -> void:
	if FileAccess.file_exists("user://save.json"):
		var dir := DirAccess.open("user://")
		if dir:
			dir.remove("save.json")

# --- add_resource ---

func test_add_resource_increases_balance() -> void:
	State.add_resource("stardust", 100.0)
	assert_eq(State.game_state.resources.stardust, 100.0)

func test_add_resource_updates_total_stat() -> void:
	State.add_resource("stardust", 250.0)
	assert_eq(State.game_state.stats.total_stardust, 250.0)

func test_add_resource_emits_resource_added() -> void:
	watch_signals(State)
	State.add_resource("stardust", 10.0)
	assert_signal_emitted_with_parameters(State, "resource_added", ["stardust", 10.0])

func test_add_lunar_updates_correct_stat() -> void:
	State.add_resource("lunar_essence", 50.0)
	assert_eq(State.game_state.stats.total_lunar_essence, 50.0)
	assert_eq(State.game_state.stats.total_stardust, 0.0)

# --- unlock thresholds ---

func test_below_threshold_no_unlock_signal() -> void:
	watch_signals(State)
	State.add_resource("stardust", 999.0)
	assert_signal_not_emitted(State, "unlock_threshold_reached")

func test_crossing_threshold_emits_unlock_signal() -> void:
	watch_signals(State)
	State.add_resource("stardust", 999.0)
	State.add_resource("stardust", 1.0)
	assert_signal_emitted_with_parameters(State, "unlock_threshold_reached", ["lunar_essence"])

func test_threshold_sets_unlock_flag() -> void:
	State.add_resource("stardust", 1000.0)
	assert_true(State.game_state.unlocks.lunar_essence)

func test_threshold_not_emitted_twice() -> void:
	watch_signals(State)
	State.add_resource("stardust", 1000.0)
	State.add_resource("stardust", 1000.0)
	assert_signal_emit_count(State, "unlock_threshold_reached", 1)

func test_solar_threshold_from_lunar() -> void:
	watch_signals(State)
	State.add_resource("lunar_essence", 1000.0)
	assert_signal_emitted_with_parameters(State, "unlock_threshold_reached", ["solar_flare"])
	assert_true(State.game_state.unlocks.solar_flare)

func test_moongate_lowers_lunar_threshold() -> void:
	State.game_state.prestige.upgrades.append("moongate")
	watch_signals(State)
	State.add_resource("stardust", 750.0)
	assert_signal_emitted(State, "unlock_threshold_reached")
	assert_true(State.game_state.unlocks.lunar_essence)

func test_sun_door_lowers_solar_threshold() -> void:
	State.game_state.prestige.upgrades.append("sun_door")
	watch_signals(State)
	State.add_resource("lunar_essence", 750.0)
	assert_signal_emitted(State, "unlock_threshold_reached")
	assert_true(State.game_state.unlocks.solar_flare)

# --- spend_resource ---

func test_spend_resource_returns_false_when_insufficient() -> void:
	assert_false(State.spend_resource("stardust", 1.0))

func test_spend_resource_does_not_mutate_on_failure() -> void:
	State.spend_resource("stardust", 1.0)
	assert_eq(State.game_state.resources.stardust, 0.0)

func test_spend_resource_returns_true_on_success() -> void:
	State.add_resource("stardust", 100.0)
	assert_true(State.spend_resource("stardust", 50.0))

func test_spend_resource_reduces_balance() -> void:
	State.add_resource("stardust", 100.0)
	State.spend_resource("stardust", 40.0)
	assert_eq(State.game_state.resources.stardust, 60.0)

func test_spend_resource_updates_spent_stat() -> void:
	State.add_resource("stardust", 100.0)
	State.spend_resource("stardust", 30.0)
	assert_eq(State.game_state.stats.spent_stardust, 30.0)

func test_spend_exact_balance_succeeds() -> void:
	State.add_resource("stardust", 50.0)
	assert_true(State.spend_resource("stardust", 50.0))
	assert_eq(State.game_state.resources.stardust, 0.0)

# --- unlock_research ---

func test_unlock_research_appends_node_id() -> void:
	State.unlock_research("root")
	assert_true(State.game_state.research.has("root"))

func test_unlock_research_emits_signal() -> void:
	watch_signals(State)
	State.unlock_research("root")
	assert_signal_emitted_with_parameters(State, "research_unlocked", ["root"])

func test_unlock_research_idempotent() -> void:
	State.unlock_research("root")
	State.unlock_research("root")
	assert_eq(State.game_state.research.size(), 1)

func test_unlock_research_signal_not_emitted_twice() -> void:
	watch_signals(State)
	State.unlock_research("root")
	State.unlock_research("root")
	assert_signal_emit_count(State, "research_unlocked", 1)

# --- prestige ---

func test_get_prestige_shard_gain_zero_on_fresh_state() -> void:
	assert_eq(State.get_prestige_shard_gain(), 0)

func test_get_prestige_shard_gain_from_stardust() -> void:
	State.game_state.stats.total_stardust = 5000.0
	assert_eq(State.get_prestige_shard_gain(), 1)

func test_get_prestige_shard_gain_from_lunar() -> void:
	State.game_state.stats.total_lunar_essence = 1000.0
	assert_eq(State.get_prestige_shard_gain(), 1)

func test_get_prestige_shard_gain_from_solar() -> void:
	State.game_state.stats.total_solar_flare = 500.0
	assert_eq(State.get_prestige_shard_gain(), 1)

func test_get_prestige_multiplier_default() -> void:
	assert_almost_eq(State.get_prestige_multiplier(), 1.0, 0.0001)

func test_get_prestige_multiplier_with_shards() -> void:
	State.game_state.prestige.shards = 5
	assert_almost_eq(State.get_prestige_multiplier(), 1.5, 0.0001)

func test_prestige_reset_returns_false_with_no_shards() -> void:
	assert_false(State.prestige_reset())

func test_prestige_reset_returns_true_with_enough_resources() -> void:
	State.game_state.stats.total_stardust = 5000.0
	assert_true(State.prestige_reset())

func test_prestige_reset_adds_shards() -> void:
	State.game_state.stats.total_stardust = 5000.0
	State.prestige_reset()
	assert_eq(State.game_state.prestige.shards, 1)

func test_prestige_reset_increments_count() -> void:
	State.game_state.stats.total_stardust = 5000.0
	State.prestige_reset()
	assert_eq(State.game_state.prestige.count, 1)

func test_prestige_reset_clears_resources() -> void:
	State.add_resource("stardust", 5000.0)
	State.game_state.stats.total_stardust = 5000.0
	State.prestige_reset()
	assert_eq(State.game_state.resources.stardust, 0.0)

func test_prestige_reset_preserves_achievements() -> void:
	State.game_state.achievements.append("first_click")
	State.game_state.stats.total_stardust = 5000.0
	State.prestige_reset()
	assert_true(State.game_state.achievements.has("first_click"))

func test_prestige_reset_preserves_prestige_upgrades() -> void:
	State.game_state.prestige.upgrades.append("quick_gather")
	State.game_state.stats.total_stardust = 5000.0
	State.prestige_reset()
	assert_true(State.game_state.prestige.upgrades.has("quick_gather"))

func test_prestige_reset_emits_signal() -> void:
	State.game_state.stats.total_stardust = 5000.0
	watch_signals(State)
	State.prestige_reset()
	assert_signal_emitted(State, "prestige_reset_complete")

func test_prestige_reset_clears_research() -> void:
	State.game_state.research.append("root")
	State.game_state.stats.total_stardust = 5000.0
	State.prestige_reset()
	assert_false(State.game_state.research.has("root"))

# --- apply_prestige_starting_bonuses ---

func test_starter_stardust_bonus() -> void:
	State.game_state.prestige.upgrades.append("starter_stardust")
	State.apply_prestige_starting_bonuses()
	assert_eq(State.game_state.resources.stardust, 500.0)

func test_ancient_memory_unlocks_root() -> void:
	State.game_state.prestige.upgrades.append("ancient_memory")
	State.apply_prestige_starting_bonuses()
	assert_true(State.game_state.research.has("root"))

func test_ancient_memory_idempotent() -> void:
	State.game_state.prestige.upgrades.append("ancient_memory")
	State.game_state.research.append("root")
	State.apply_prestige_starting_bonuses()
	assert_eq(State.game_state.research.size(), 1)

# --- save / load ---

func test_save_load_round_trip() -> void:
	State.add_resource("stardust", 1234.0)
	State.add_resource("lunar_essence", 56.0)
	State.game_state.upgrades.stardust.telescope = 3
	State.save_game()
	State.reset_game()
	assert_eq(State.game_state.resources.stardust, 0.0)
	State.load_game()
	assert_almost_eq(State.game_state.resources.stardust, 1234.0, 0.0001)
	assert_almost_eq(State.game_state.resources.lunar_essence, 56.0, 0.0001)
	assert_eq(State.game_state.upgrades.stardust.telescope, 3)

func test_load_returns_false_with_no_save() -> void:
	assert_false(State.load_game())

func test_reset_game_clears_all_state() -> void:
	State.add_resource("stardust", 500.0)
	State.game_state.prestige.shards = 10
	State.reset_game()
	assert_eq(State.game_state.resources.stardust, 0.0)
	assert_eq(State.game_state.prestige.shards, 0)

# --- deep_merge ---

func test_deep_merge_scalar_overwrites() -> void:
	var target := {"a": 1, "b": 2}
	var source := {"b": 99}
	State.deep_merge(target, source)
	assert_eq(target.b, 99)
	assert_eq(target.a, 1)

func test_deep_merge_zero_overwrites() -> void:
	var target := {"a": 5}
	var source := {"a": 0}
	State.deep_merge(target, source)
	assert_eq(target.a, 0)

func test_deep_merge_nested_dict_recurses() -> void:
	var target := {"outer": {"inner": 1, "kept": 2}}
	var source := {"outer": {"inner": 99}}
	State.deep_merge(target, source)
	assert_eq(target.outer.inner, 99)
	assert_eq(target.outer.kept, 2)
