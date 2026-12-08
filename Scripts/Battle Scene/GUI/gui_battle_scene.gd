extends Control
class_name GUI_Battle_Scene
## The top-layer Controller class for Battle Scene UI elements
##
## The top-layer Controller class node for Battle Scene UI elements.
## If you want to update the UI from somewhere else, it's best to go
## through this and let it delicate to sub-classes

## ???
static var gui_battle_scene: GUI_Battle_Scene = null

## The HP Panel Node
@onready var hp_panel: GUI_HP_Panel = $player_stats/hp_panel
## The Weapon Carge Bar Node
@onready var charge: GUI_Charge = $player_stats/weapon/charge
## The Weapon Energy Indicator Node
@onready var energy: GUI_Energy = $player_stats/weapon/energy

## Sets the initial HP values for the GUI
func set_up_hp_player(current_hp: int, max_hp: int):
	hp_panel.set_up(current_hp, max_hp)

## Sets the initial Weapon Charge values for the GUI
func set_up_charge(max_weapon_charge: float, max_charges: int):
	charge.set_up(max_weapon_charge, max_charges)

## Sets up the initial Energy 
func set_up_energy(battery_count: int, battery_capacity: float):
	energy.set_up(battery_count, battery_capacity)

func update_hp_player(current_hp: int):
	hp_panel.update_hp(current_hp)

func set_weapon_charge_bar_value(current_weapon_charge: float):
	charge.set_weapon_charge_bar_value(current_weapon_charge)

func set_current_charge_value(current_charges: int):
	charge.set_current_charge_value(current_charges)

func update_energy_total(current_battery: int, current_value: float):
	energy.update_energy_total(current_battery, current_value)
