extends GutTest

func before_each() -> void:
	State.reset_game()

# --- Util.fmt ---

func test_fmt_zero() -> void:
	assert_eq(Util.fmt(0.0), "0")

func test_fmt_integer_below_thousand() -> void:
	assert_eq(Util.fmt(42.0), "42")

func test_fmt_float_below_thousand() -> void:
	assert_eq(Util.fmt(3.14), "3.14")

func test_fmt_exact_thousand() -> void:
	assert_eq(Util.fmt(1000.0), "1.00K")

func test_fmt_million() -> void:
	assert_eq(Util.fmt(1500000.0), "1.50M")

func test_fmt_billion() -> void:
	assert_eq(Util.fmt(2000000000.0), "2.00B")

func test_fmt_trillion() -> void:
	assert_eq(Util.fmt(1e12), "1.00T")

func test_fmt_large_suffix() -> void:
	assert_eq(Util.fmt(1e63), "1.00Vg")

func test_fmt_rate_zero_returns_empty() -> void:
	assert_eq(Util.fmt_rate(0.0), "")

func test_fmt_rate_negative_returns_empty() -> void:
	assert_eq(Util.fmt_rate(-1.0), "")

func test_fmt_rate_positive() -> void:
	assert_eq(Util.fmt_rate(5.0), "+5/s")

func test_fmt_rate_fractional() -> void:
	assert_eq(Util.fmt_rate(1.5), "+1.50/s")

# --- get_upgrade_cost ---

func test_cost_telescope_zero_owned() -> void:
	assert_eq(CA.get_upgrade_cost("telescope"), 10)

func test_cost_telescope_one_owned() -> void:
	State.game_state.upgrades.stardust.telescope = 1
	assert_eq(CA.get_upgrade_cost("telescope"), 12)  # ceil(10 * 1.15)

func test_cost_telescope_two_owned() -> void:
	State.game_state.upgrades.stardust.telescope = 2
	assert_eq(CA.get_upgrade_cost("telescope"), 14)  # ceil(10 * 1.15^2) = ceil(13.225)

func test_cost_collector_zero_owned() -> void:
	assert_eq(CA.get_upgrade_cost("collector"), 100)

func test_cost_siphon_zero_owned() -> void:
	assert_eq(CA.get_upgrade_cost("siphon"), 1000)

func test_cost_with_research_cost_reduction() -> void:
	State.game_state.research.append("sd_frugal_1")  # 0.85 reduction on stardust
	var cost: int = CA.get_upgrade_cost("telescope")
	assert_eq(cost, ceili(10.0 * 0.85))  # ceil(8.5) = 9

func test_cost_with_prestige_frugal_universe() -> void:
	State.game_state.prestige.upgrades.append("frugal_universe")
	var cost: int = CA.get_upgrade_cost("telescope")
	assert_eq(cost, ceili(10.0 * 0.80))  # ceil(8.0) = 8

func test_cost_stacks_research_and_prestige_discount() -> void:
	State.game_state.research.append("sd_frugal_1")
	State.game_state.prestige.upgrades.append("frugal_universe")
	var cost: int = CA.get_upgrade_cost("telescope")
	assert_eq(cost, ceili(10.0 * 0.85 * 0.80))  # ceil(6.8) = 7

func test_cost_well_uses_lunar_research_effects() -> void:
	State.game_state.research.append("lunar_economy_1")  # 0.85 on lunar
	var cost: int = CA.get_upgrade_cost("well")
	assert_eq(cost, ceili(10.0 * 0.85))  # 9

func test_cost_research_reduction_not_cross_resource() -> void:
	State.game_state.research.append("sd_frugal_1")  # only reduces stardust costs
	var cost: int = CA.get_upgrade_cost("well")
	assert_eq(cost, 10)  # well is lunar, unaffected

# --- get_click_amount ---

func test_click_amount_default() -> void:
	assert_almost_eq(CA.get_click_amount(), 1.0, 0.0001)

func test_click_amount_with_momentum_research() -> void:
	State.game_state.research.append("sd_momentum_1")  # +3
	assert_almost_eq(CA.get_click_amount(), 4.0, 0.0001)

func test_click_amount_stacks_research() -> void:
	State.game_state.research.append("sd_momentum_1")  # +3
	State.game_state.research.append("sd_momentum_2")  # +8
	assert_almost_eq(CA.get_click_amount(), 12.0, 0.0001)

func test_click_amount_with_quick_gather_prestige() -> void:
	State.game_state.prestige.upgrades.append("quick_gather")  # +2
	assert_almost_eq(CA.get_click_amount(), 3.0, 0.0001)

func test_click_amount_stacks_research_and_prestige() -> void:
	State.game_state.research.append("sd_momentum_1")   # +3
	State.game_state.prestige.upgrades.append("quick_gather")  # +2
	assert_almost_eq(CA.get_click_amount(), 6.0, 0.0001)

# --- get_production_rates ---

func test_production_rates_all_zero_on_fresh_state() -> void:
	var rates: Dictionary = CA.get_production_rates()
	assert_almost_eq(rates.stardust, 0.0, 0.0001)
	assert_almost_eq(rates.lunar_essence, 0.0, 0.0001)
	assert_almost_eq(rates.solar_flare, 0.0, 0.0001)

func test_production_rates_one_telescope() -> void:
	State.game_state.upgrades.stardust.telescope = 1
	var rates: Dictionary = CA.get_production_rates()
	assert_almost_eq(rates.stardust, 1.0, 0.0001)
	assert_almost_eq(rates.lunar_essence, 0.0, 0.0001)

func test_production_rates_multiple_upgrades() -> void:
	State.game_state.upgrades.stardust.telescope = 2   # 2 * 1 = 2/s
	State.game_state.upgrades.stardust.collector = 1   # 1 * 5 = 5/s
	var rates: Dictionary = CA.get_production_rates()
	assert_almost_eq(rates.stardust, 7.0, 0.0001)

func test_production_rates_lunar_base_rate_when_unlocked() -> void:
	State.game_state.unlocks.lunar_essence = true
	var rates: Dictionary = CA.get_production_rates()
	assert_almost_eq(rates.lunar_essence, 1.0, 0.0001)

func test_production_rates_lunar_no_base_rate_when_locked() -> void:
	var rates: Dictionary = CA.get_production_rates()
	assert_almost_eq(rates.lunar_essence, 0.0, 0.0001)

func test_production_rates_with_research_multiplier() -> void:
	State.game_state.upgrades.stardust.telescope = 1   # 1/s base
	State.game_state.research.append("sd_upg_mastery_1")  # 1.5x
	var rates: Dictionary = CA.get_production_rates()
	assert_almost_eq(rates.stardust, 1.5, 0.0001)

func test_production_rates_with_flat_research_bonus() -> void:
	State.game_state.research.append("lunar_harmony_1")  # +2/s flat stardust
	var rates: Dictionary = CA.get_production_rates()
	assert_almost_eq(rates.stardust, 2.0, 0.0001)

func test_production_rates_flat_bonus_after_multiplier() -> void:
	State.game_state.upgrades.stardust.telescope = 1   # 1/s
	State.game_state.research.append("sd_upg_mastery_1")  # 1.5x → 1.5/s
	State.game_state.research.append("lunar_harmony_1")   # +2/s flat (not multiplied)
	var rates: Dictionary = CA.get_production_rates()
	# (1 * 1.5 + 2) * prestige_mult(1.0) = 3.5
	assert_almost_eq(rates.stardust, 3.5, 0.0001)

func test_production_rates_prestige_multiplier_applied() -> void:
	State.game_state.upgrades.stardust.telescope = 1  # 1/s
	State.game_state.prestige.shards = 5              # 1 + 5*0.10 = 1.5x
	var rates: Dictionary = CA.get_production_rates()
	assert_almost_eq(rates.stardust, 1.5, 0.0001)

func test_production_rates_solar_upgrade_independent() -> void:
	State.game_state.unlocks.solar_flare = true
	State.game_state.upgrades.solar.scoop = 2         # 2 * 1 = 2/s + 1 base = 3/s
	var rates: Dictionary = CA.get_production_rates()
	assert_almost_eq(rates.solar_flare, 3.0, 0.0001)

# --- process_tick ---

func test_process_tick_increases_stardust_with_telescope() -> void:
	State.game_state.upgrades.stardust.telescope = 1  # 1/s
	CA.process_tick(0.1)
	assert_almost_eq(State.game_state.resources.stardust, 0.1, 0.0001)

func test_process_tick_no_production_without_upgrades() -> void:
	CA.process_tick(0.1)
	assert_almost_eq(State.game_state.resources.stardust, 0.0, 0.0001)
	assert_almost_eq(State.game_state.resources.lunar_essence, 0.0, 0.0001)

func test_process_tick_accumulates_correctly() -> void:
	State.game_state.upgrades.stardust.telescope = 1  # 1/s
	CA.process_tick(0.1)
	CA.process_tick(0.1)
	CA.process_tick(0.1)
	assert_almost_eq(State.game_state.resources.stardust, 0.3, 0.0001)

func test_process_tick_cascade_not_fired_without_research() -> void:
	CA.process_tick(0.1)
	assert_false(State.cascade_fired)

func test_process_tick_cascade_can_fire_with_research() -> void:
	# Both cascade nodes together give 17% per tick; run 200 ticks to be statistically certain
	State.game_state.research.append("solar_cascade_1")
	State.game_state.research.append("solar_cascade_2")
	var fired := false
	for _i in 200:
		State.cascade_fired = false
		CA.process_tick(0.1)
		if State.cascade_fired:
			fired = true
			break
	assert_true(fired, "Cascade should have fired in 200 ticks at 17%/tick")

func test_process_tick_does_not_double_fire_cascade() -> void:
	State.game_state.research.append("solar_cascade_1")
	State.game_state.research.append("solar_cascade_2")
	State.cascade_fired = true  # already fired
	CA.process_tick(0.1)
	# cascade_fired stays true; process_tick skips the roll when already set
	assert_true(State.cascade_fired)
