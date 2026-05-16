extends Button

const UPGRADE_DISPLAY_NAMES: Dictionary = {
	"telescope": "Telescope", "collector": "Collector", "siphon": "Siphon",
	"well": "Well",           "condenser": "Condenser", "alchemist": "Alchemist",
	"scoop": "Scoop",         "forge": "Forge",         "reactor": "Reactor",
}

var upgrade_name: String = ""

@onready var _name_label: Label = $VBoxContainer/UpgradeName
@onready var _cost_label: Label = $VBoxContainer/UpgradeCost
@onready var _owned_label: Label = $VBoxContainer/UpgradeOwned

func setup(uname: String) -> void:
	upgrade_name = uname
	_name_label.text = UPGRADE_DISPLAY_NAMES.get(uname, uname)
	refresh()

func refresh() -> void:
	if upgrade_name.is_empty():
		return
	var cost: int = CA.get_upgrade_cost(upgrade_name)
	var group: String = CA.UPGRADE_GROUP.get(upgrade_name, "stardust")
	var resource: String = CA.UPGRADE_RESOURCE.get(upgrade_name, "stardust")
	var owned: int = State.game_state.upgrades.get(group, {}).get(upgrade_name, 0)
	var balance: float = State.game_state.resources.get(resource, 0.0)
	_cost_label.text = Util.fmt(cost)
	_owned_label.text = "x%d" % owned
	disabled = balance < float(cost)
