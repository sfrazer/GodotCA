# CLAUDE.md

This file provides guidance to Claude Code when working with this repository.

## Project Overview

**Celestial Alchemist** — a desktop incremental game (Windows/Mac/Linux) built in **Godot 4.x** with **GDScript**. No C#. No build step beyond the Godot export pipeline.

- **Run locally**: Open `project.godot` in the Godot editor, press F5.
- **Save data**: `user://save.json` via `FileAccess`. On desktop this is `~/.local/share/godot/app_userdata/Celestial Alchemist/` (Linux), `~/Library/Application Support/Celestial Alchemist/` (Mac), or `%APPDATA%\Godot\app_userdata\Celestial Alchemist\` (Windows).

This is a port of a web-based original. See the **Web-to-Godot Reference** section for the full mapping.

---

## File Structure

```
project.godot
addons/
  gut/                       — Godot Unit Testing framework
  godotsteam/                — GodotSteam binaries (present but plugin disabled)
autoloads/
  Research.gd                — RESEARCH_NODES data + helpers (registered first)
  State.gd                   — game_state dict; all mutable state lives here
  Engine.gd                  — stateless production logic, cost formulas, tick (registered as autoload `CA`)
  Util.gd                    — pure helpers: fmt(), fmt_rate()
scenes/
  Main.tscn + Main.gd        — root scene; owns overlay management + game tick Timer
  ui/
    HUD.tscn + HUD.gd        — resource amounts, rates, action buttons
    Shop.tscn + Shop.gd      — upgrade/unlock buttons per resource tier
    ResearchTree.tscn + .gd  — full-screen overlay, 22-node graph
    Achievements.tscn + .gd  — full-screen overlay, achievement grid
    Prestige.tscn + .gd      — full-screen overlay, shard stats + permanent upgrades
  fx/
    Starfield.tscn + .gd     — warp starfield background (CanvasLayer z=1)
    CascadeBurst.tscn + .gd  — Radiant Cascade particle FX (CanvasLayer z=70)
    ParticleMonitor.tscn + .gd — bouncing upgrade-count dots (CanvasLayer z=65)
    Orb.tscn + .gd           — periodic clickable bouncing orb (CanvasLayer z=40)
  widgets/
    Toast.tscn + .gd         — transient unlock/achievement notification
    FloatText.tscn + .gd     — rising "+N Resource" floating label
resources/
  theme.tres                 — global UI theme (cosmic dark, applied via project.godot [gui])
tests/
  test_engine.gd             — upgrade costs, click amount, production rates
  test_state.gd              — spend_resource, save/load round-trip, prestige_reset
  test_research.gd           — node states, can_unlock_node, get_research_effects
```

---

## Architecture

### Autoload Singletons

Registered in Project Settings → Autoloads in this order:
1. `Research` — must load first; CA and Main both depend on it
2. `State` — owns all mutable game data; all writes go through here
3. `CA` — stateless logic; reads from State, never writes directly (`autoloads/Engine.gd`, registered as `CA` to avoid shadowing Godot's built-in `Engine` class)
4. `Util` — pure helpers: `fmt()`, `fmt_rate()`

Access anywhere as `Research.get_node_state(id)`, `State.game_state`, `CA.get_upgrade_cost(name)`.

> **Naming note**: The game logic autoload file is `autoloads/Engine.gd` but is registered as `CA` in project.godot. Godot's built-in `Engine` class takes precedence in GDScript's global namespace, making `Engine.method()` resolve to the native class rather than the autoload. Always use `CA.method()` in code.

### Dual-Loop Design (critical)

The game has two independent loops — do not collapse them:

**Game tick** (10 Hz, fixed):
- `Timer` node in `Main.tscn`, `wait_time = 0.1`, `autostart = true`
- `timeout` signal → `CA.process_tick(0.1)`
- Handles production, cascade rolls, unlock threshold checks, achievement checks

**Visual loop** (display refresh rate):
- `_process(delta)` on `Starfield.gd`, `CascadeBurst.gd`, `ParticleMonitor.gd`, `Orb.gd`
- `delta` capped at `0.1` to handle lag spikes: `delta = min(delta, 0.1)`
- UI label updates (`HUD.gd`, `Shop.gd`) also live here

**Never** tie production math to `_process` — it must run at exactly 10 Hz regardless of frame rate.

### Overlay Management

Research, Achievements, and Prestige are mutually exclusive full-screen overlays.
- Each is a `CanvasLayer` (z=50) toggled via `visible`
- `Main.gd` owns all show/hide logic; opening one closes the others
- `render_*` functions (full grid/tree rebuild) are called **only** on open or after a purchase — never from `_process`
- `update_*` functions (live number refreshes) are safe to call from `_process`

### Signal Architecture

State emits signals; UI listens. Never poll flags from `_process` when a signal will do.

Key signals on `State`:
```gdscript
signal unlock_threshold_reached(resource_name: String)  # replaces _pendingUnlockShow polling
signal resource_added(resource: String, amount: float)   # drives achievement checks
signal research_unlocked(node_id: String)                # drives achievement checks
signal prestige_reset_complete                           # triggers UI full rebuild
```

`Shop.gd` connects to `unlock_threshold_reached` to show unlock buttons.
`Achievements.gd` connects to `resource_added` and `research_unlocked` instead of polling every frame.

---

## Naming Conventions

GDScript snake_case throughout. Prefixes mirror the web original:

- `get_*` — pure read, no side effects (e.g. `get_upgrade_cost`, `get_production_rates`, `get_node_state`)
- `try_*` — mutation that can fail; returns `true` on success, `false` on failure (e.g. `try_buy_upgrade`, `try_unlock_research_node`, `try_buy_prestige_upgrade`)
- `*_reset` — wipes a significant chunk of state (e.g. `prestige_reset`, `reset_game`)
- `add_*` / `spend_*` — unconditional resource mutations; `spend_*` also updates stat tracking
- `update_*` — UI refresh, no return value, safe to call from `_process`
- `render_*` — full UI section rebuild; call only on open or after a purchase, never from `_process`
- `_*` — private to the script; not called from other files

---

## Data Placement

Static data arrays live in the file that primarily interacts with them:
- `RESEARCH_NODES` / `RESEARCH_NODE_MAP` in `Research.gd`
- `PRESTIGE_UPGRADES`, `UPGRADE_BASE_RATES`, `UPGRADE_BASE_COSTS`, `UPGRADE_RESOURCE`, `UPGRADE_GROUP` in `Engine.gd` (accessed via `CA`)

When adding new content, add data to the same file as the functions that read it.

---

## GDScript Gotchas

These are non-obvious rules that have bitten us before — follow them exactly:

- **Always use `CA.method()`**, never `Engine.method()`. Godot's built-in `Engine` class shadows the autoload.
- **Dictionary dot-access returns `Variant`**. Never use `:=` inference on dict values — always annotate explicitly: `var x: Dictionary = State.game_state.upgrades`. Using `:=` causes parse errors when the value is used arithmetically.
- **`const` arrays must be untyped**: use `const FOO: Array = [...]` not `const FOO: Array[String] = [...]` — the typed form is a parse error in GDScript 4 const context.
- **`render_prestige_overlay()` must use `call_deferred`** when called from a button press handler. Destroying button nodes during their own `pressed` signal crashes.
- **Never call `render_*` from `_process`**. Use `update_*` for live refreshes and the `_needs_render` / `_was_visible` pattern to trigger renders only on overlay open.

---

## Core Mechanics

### Resources
Stardust (click to gather) → Lunar Essence (unlocked at threshold) → Solar Flare (unlocked at threshold).
Lunar and Solar auto-generate at 1/s base once unlocked.

Unlock thresholds (affected by prestige upgrades):
- Lunar Essence: 1,000 Stardust (750 with `moongate` prestige upgrade)
- Solar Flare: 1,000 Lunar Essence (750 with `sun_door` prestige upgrade)

### Upgrades
3 tiers per resource:

| Resource | Tier 1 | Tier 2 | Tier 3 |
|----------|--------|--------|--------|
| Stardust | Telescope (1/s) | Collector (5/s) | Siphon (10/s) |
| Lunar | Well (1/s) | Condenser (5/s) | Alchemist (10/s) |
| Solar | Scoop (1/s) | Forge (5/s) | Reactor (10/s) |

Base costs: 10 / 100 / 1,000. Cost formula:
```
ceil(base_cost × 1.15^owned × cost_reduction_multiplier × prestige_discount)
```

### Research Tree
22-node graph. `Research.gd` holds `RESEARCH_NODES` array and `RESEARCH_NODE_MAP` dict.
5 effect types: `multiplier`, `cost_reduction`, `click_bonus`, `flat`, `cross_resource`.
Full tree structure: root → 3 branch gates → 9 sub-branches (3 per resource, 2 nodes each).
See Research Tree section below for full node listing.

### Prestige / Cosmic Rebirth
Shard formula: `floor(sqrt(total_stardust / 5000) + total_lunar_essence / 1000 + total_solar_flare / 500)`
Passive multiplier: `1 + shards × 0.10` applied to all production as final step.
On rebirth: resources, upgrades, unlocks, stats, research reset. Achievements and shards persist.

### Bouncing Orb
- First spawn deferred 60s after `Main._ready()`
- Velocity: `0.1–0.5 px/frame` per axis, randomized direction
- On click: awards `10 + randi() % 41` of highest unlocked resource, shows FloatText
- Respawns after 60–600 seconds

---

## Research Tree

### Node Structure
```gdscript
{
  "id": String,
  "name": String,
  "description": String,
  "branch": String,      # "stardust" | "lunar" | "solar" | null
  "sub_branch": String,  # slug | null
  "position": int,       # 0 or 1 within sub-branch
  "requires": Array,     # prerequisite node IDs
  "cost": { "resource": String, "amount": float },
  "effect": { "type": String, "target": String, "value": float },
  "layout": { "x": float, "y": float }  # pixel coords in 1200×800 logical canvas
}
```

### Effect Types
- `multiplier` — multiplicative to a resource or upgrade-group production rate
- `cost_reduction` — multiplier on upgrade purchase cost (stacked multiplicatively)
- `click_bonus` — flat additive to per-click gather amount
- `flat` — additive to per-second production (applied after multipliers)
- `cross_resource` — probability per tick for Radiant Cascade burst

### All 22 Nodes

**Root** (requires 500 SD):
- `root` — unlocks the full tree

**Branch Gates**:
- `stardust_branch` (2,000 SD) — unlocks stardust sub-branches
- `lunar_branch` (500 LE) — unlocks lunar sub-branches
- `solar_branch` (200 SF) — unlocks solar sub-branches

**Stardust Sub-branches**:
- `sd_upg_mastery_1` ×1.5 stardust upgrade mult (5k SD) → `sd_upg_mastery_2` ×2.5 (25k SD)
- `sd_frugal_1` ×0.85 stardust cost reduction (4k SD) → `sd_frugal_2` ×0.70 (20k SD)
- `sd_momentum_1` +3 click bonus (3k SD) → `sd_momentum_2` +8 click bonus (15k SD)

**Lunar Sub-branches**:
- `lunar_phase_1` ×1.5 lunar mult (1.5k LE) → `lunar_phase_2` ×2.5 (8k LE)
- `lunar_economy_1` ×0.85 lunar cost reduction (1.2k LE) → `lunar_economy_2` ×0.70 (6k LE)
- `lunar_harmony_1` +2/s flat stardust (2k LE) → `lunar_harmony_2` +6/s flat stardust (10k LE)

**Solar Sub-branches**:
- `solar_intense_1` ×1.5 solar mult (500 SF) → `solar_intense_2` ×2.5 (2.5k SF)
- `solar_frugal_1` ×0.85 solar cost reduction (400 SF) → `solar_frugal_2` ×0.70 (2k SF)
- `solar_cascade_1` 5%/tick cross-resource burst (600 SF) → `solar_cascade_2` 12%/tick (3k SF)

### Rendering
`ResearchTree.tscn` contains a `CanvasLayer` (z=50) with a scrollable `Control` canvas sized 1240×640.
- Each node is a `Button` instanced at its `layout` position; stored in `_node_buttons` dict
- Edges are `Line2D` nodes: gold (`rgba(255,215,0,0.6)`) if both endpoints unlocked, dim white otherwise
- Single `PanelContainer` tooltip tracks mouse position via `_process`; hidden when not hovering a node
- `refresh_node_states()` — updates button modulate/disabled each frame while overlay is open (safe, no node destruction)
- `render_research_tree()` — instantiates all node and edge scenes; called only on first open (guarded by `_rendered` flag)
- On `prestige_reset_complete`: clears `_rendered`, queues children free, hides overlay

---

## Prestige Upgrades

Defined in `PRESTIGE_UPGRADES` array in `Engine.gd`:

| ID | Name | Cost | Effect |
|----|------|------|--------|
| `starter_stardust` | Stardust Cache | 3 | Begin each run with 500 Stardust |
| `quick_gather` | Practiced Hands | 3 | +2 stardust per gather click |
| `ancient_memory` | Ancient Memory | 5 | Begin each run with root research unlocked |
| `moongate` | Moongate | 5 | Lunar Essence unlocks at 750 Stardust |
| `sun_door` | Sun Door | 7 | Solar Flare unlocks at 750 Lunar Essence |
| `frugal_universe` | Frugal Universe | 8 | All upgrade costs permanently ×0.80 |

---

## gameState Shape

```gdscript
# State.gd — game_state dict
var game_state := {
  "version": "1.0.0",
  "resources": { "stardust": 0.0, "lunar_essence": 0.0, "solar_flare": 0.0 },
  "upgrades": {
    "stardust": { "telescope": 0, "collector": 0, "siphon": 0 },
    "lunar":    { "well": 0, "condenser": 0, "alchemist": 0 },
    "solar":    { "scoop": 0, "forge": 0, "reactor": 0 }
  },
  "unlocks": { "lunar_essence": false, "solar_flare": false },
  "stats": {
    "total_stardust": 0.0, "total_lunar_essence": 0.0, "total_solar_flare": 0.0,
    "spent_stardust": 0.0, "spent_lunar_essence": 0.0, "spent_solar_flare": 0.0,
    "total_clicks": 0, "total_orb_clicks": 0
  },
  "achievements": [],   # Array of unlocked achievement ID strings
  "research": [],       # Array of unlocked research node ID strings
  "prestige": {
    "shards": 0, "count": 0,
    "upgrades": []      # Array of purchased prestige upgrade ID strings
  }
}
```

Transient fields (not serialized): `cascade_fired` (bool), `pending_unlock_show` (dict). These are plain vars on `State`, not inside `game_state`.

### Key State Functions

```gdscript
State.add_resource(resource: String, amount: float) -> void
State.spend_resource(resource: String, amount: float) -> bool
State.unlock_research(node_id: String) -> void
State.get_prestige_shard_gain() -> int   # floor(sqrt(total_sd/5000) + total_le/1000 + total_sf/500)
State.get_prestige_multiplier() -> float  # 1 + shards * 0.10
State.apply_prestige_starting_bonuses() -> void
State.prestige_reset() -> bool
State.save_game() -> void
State.load_game() -> bool
State.reset_game() -> void
```

`deep_merge(target: Dictionary, source: Dictionary)` — source values always win for scalar keys (no null guard). Ensures `load_game()` correctly overwrites defaults.

---

## Save System

```gdscript
# State.gd
func save_game() -> void:
    var file := FileAccess.open("user://save.json", FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(_serializable_state()))

func load_game() -> bool:
    if not FileAccess.file_exists("user://save.json"):
        return false
    var file := FileAccess.open("user://save.json", FileAccess.READ)
    if not file:
        return false
    var data = JSON.parse_string(file.get_as_text())
    if data == null or typeof(data) != TYPE_DICTIONARY:
        return false
    deep_merge(game_state, data)
    return true

func _serializable_state() -> Dictionary:
    return game_state.duplicate(true)
```

---

## Number Formatting

All resource counts and rates use `Util.fmt(n)` and `Util.fmt_rate(n)`. Tiers:

```
K=1e3, M=1e6, B=1e9, T=1e12, Qa=1e15, Qi=1e18, Sx=1e21, Sp=1e24,
Oc=1e27, No=1e30, Dc=1e33, UDc=1e36, DDc=1e39, TDc=1e42, QaDc=1e45,
QiDc=1e48, SxDc=1e51, SpDc=1e54, OcDc=1e57, NoDc=1e60,
Vg=1e63, UVg=1e66, DVg=1e69, TVg=1e72, QaVg=1e75, QiVg=1e78,
SxVg=1e81, SpVg=1e84, OcVg=1e87, NoVg=1e90, Tg=1e93, UTg=1e96, DTg=1e99
```

Rate display: `+{fmt(n)}/s`. Zero rates display as empty string.

---

## Visual Effects

### Starfield (`Starfield.tscn`, CanvasLayer z=1)
160 stars, warp/travel effect drawn via `_draw()` on a `Node2D` child.
Each star has `angle` (fixed) and `r` (grows outward from screen center). Drawn as streaks from previous `r` to current `r`.

```
dr/dt = (10 + r) × global_speed
global_speed = 1 + log10(1 + total_resources) × 0.6
```

Where `total_resources = stardust + lunar_essence + solar_flare` (current balance).
Stars respawn near center when `r > max_r`. Alpha: `(0.3 + 0.7 × r/max_r) × brightness`.

Background gradient drawn on canvas each frame. Color lerps between three states using exponential ease:
```gdscript
var f := 1.0 - exp(-1.15 * delta)  # ~4 seconds to 99%
_bg_color = _bg_color.lerp(target_color, f)
```
Three gradient states: base `#1a0040` → lunar `#001a40` → solar `#1a0800`. On first frame, snap immediately (avoids jank on loaded saves).

Dictionary values used in arithmetic must be explicitly cast: `star.r as float`, `star.angle as float`. Never use `:=` inference on dict values.

### Cascade Burst (`CascadeBurst.tscn`, CanvasLayer z=70)
`CPUParticles2D` node, 12 particles per burst, orange (`#ff9f43`), lifetime ~0.6s.
Triggered when `State.cascade_fired` is true; reset the flag immediately after emitting.
Sets `global_position` from the Solar HUD node's rect center at emit time.

### Particle Monitor (`ParticleMonitor.tscn`, CanvasLayer z=65)
Custom `Control` with `_draw()`. Fixed size (220×140).
One bouncing dot per upgrade unit owned: gold (`#ffd700`) stardust, blue (`#7eb8f7`) lunar, orange (`#ff9f43`) solar.
On upgrade count increase: add dot. On `prestige_reset_complete`: clear all dots.
Dots bounce off container edges. Call `queue_redraw()` each frame.

### Orb (`Orb.tscn`, CanvasLayer z=40)
`Control` with `_process(delta)` velocity bounce — not a physics body.
Velocity per axis in px/frame (not multiplied by delta). Bounce by negating velocity on viewport edge hit.
Click via `_gui_input`: awards `10 + randi() % 41` of highest unlocked resource, shows FloatText.
60s initial spawn delay; 60–600s random respawn after each despawn.

---

## UI Conventions

- Shop sections hidden until their resource is unlocked (`visible = false`).
- Shop section headers show live passive production rate (`+N.NN/s`).
- Buy buttons: three-line layout — label (top), cost (middle), owned count (bottom).
- "Reset Universe" requires confirmation dialog before clearing state.
- The Research button gets a gold tint when any node is in `unlockable` state (checked in `HUD.update_hud()`).
- Overlays are CanvasLayer z=50; they open below the HUD (z=10).
- The Rebirth button is hidden until `get_prestige_shard_gain() >= 1`; shows a purple glow animation when visible.
- `update_prestige_stats()` (live number refresh) runs every frame when prestige overlay is open.
- `render_prestige_overlay()` (full grid rebuild) is called only on open or after a purchase via `call_deferred`.

### z-index / CanvasLayer Stack
```
Starfield       z=1
HUD             z=10
Orb             z=40
Overlays        z=50
Tooltip         z=60
ParticleMonitor z=65
CascadeBurst    z=70
Toasts          z=80
```

---

## Testing (GUT)

GUT 9.6.0 is in `addons/gut/` and enabled in project.godot.

Run all tests headlessly:
```bash
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/
```
Or use the GUT panel in the Godot editor.

Test files:
- `tests/test_engine.gd` — `get_upgrade_cost`, `get_click_amount`, `get_production_rates`, `process_tick`
- `tests/test_state.gd` — `spend_resource`, save/load round-trip, `prestige_reset`
- `tests/test_research.gd` — `get_node_state`, `can_unlock_node`, `get_research_effects`

Each test file calls `State.reset_game()` in `before_each()` for a fresh state.

---

## Web-to-Godot Reference

| Web (original) | Godot (this repo) |
|----------------|-------------------|
| `js/research.js` | `autoloads/Research.gd` |
| `js/state.js` | `autoloads/State.gd` |
| `js/engine.js` | `autoloads/Engine.gd` (registered as autoload `CA`) |
| `js/game.js` | `scenes/Main.gd` + `scenes/ui/*.gd` |
| `index.html` | `scenes/Main.tscn` + `scenes/ui/*.tscn` |
| `style.css` | `resources/theme.tres` + inline properties |
| `setInterval(..., 100)` | `Timer` node, `wait_time=0.1`, `autostart=true` |
| `requestAnimationFrame(uiLoop)` | `_process(delta)` |
| `localStorage` | `FileAccess` → `user://save.json` |
| Canvas 2D starfield + FX | `Node2D._draw()` / `CPUParticles2D` |
| SVG `<line>` edges in research tree | `Line2D` nodes in `render_research_tree()` |
| DOM event delegation (`closest`) | Per-container script, signal source by node name/group |
| `gameState._pendingUnlockShow` flag | `State` signal: `unlock_threshold_reached(resource_name)` |
| Achievement polling every RAF frame | Signals: `State.resource_added`, `State.research_unlocked` |
| `renderPrestigeOverlay()` guard | Never call `render_*` from `_process`; use `call_deferred` from button handlers |
| `test/tests.js` | `tests/test_*.gd` (GUT framework) |
| `UPGRADE_BASE_RATES` / `UPGRADE_BASE_COSTS` | Same constants in `Engine.gd` (access via `CA`) |
| `RESEARCH_NODES` array | Same array in `Research.gd`, keys renamed to snake_case |
| `deepMerge(target, source)` | `State.deep_merge(target, source)` — source always wins |
| `fmt(n)` number formatter | `Util.fmt(n)` / `Util.fmt_rate(n)` — registered autoload `Util` |
