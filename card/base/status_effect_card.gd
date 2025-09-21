extends Card

class_name StatusEffectCard

## Name of StatusEffect to apply
@export var status_effect_name:String:set=_set_status_effect_name
func _set_status_effect_name(val:String):
	status_effect_name = val
	description = update_description()

## Level of StatusEffect to apply
@export var status_effect_level:int = 1:set=_set_status_effect_level
func _set_status_effect_level(val:int):
	status_effect_level = val
	description = update_description()

## Chance of successfully applying StatusEffect
@export_range(0.0, 1.0, 0.05) var apply_chance:float = 1.0:set=_set_apply_chance
func _set_apply_chance(val:float):
	apply_chance = val
	description = update_description()

## Whether to target opponent or user
@export var target_self:bool = false:set=_set_target_self
func _set_target_self(val:bool):
	target_self = val
	description = update_description()

## Update description based on status effect info
func update_description() -> String:
	var s:String = ""
	var give_s:String
	if is_equal_approx(apply_chance, 1.0):
		give_s = "Gives"
	elif apply_chance >= 0.7:
		give_s = "High chance of giving"
	elif apply_chance >= 0.4:
		give_s = "Moderate chance of giving"
	elif apply_chance >= 0.2:
		give_s = "Low chance of giving"
	else:
		give_s = "Very low chance of giving"
		
	var lvl_s:String
	if status_effect_level == 1:
		lvl_s = ""
	else:
		lvl_s = " (lvl %d) " % status_effect_level
		
	var target_s:String
	if target_self:
		target_s = "to user"
	else:
		target_s = "to target"
	
	s = "%s \"%s\" Effect%s %s" % [give_s, status_effect_name.capitalize(), lvl_s, target_s]

	return s

func _ready() -> void:
	description = update_description()
	super()
	

func do_use():
	user.add_named_turn_phase("status_effect_phase", {
		"status_effect":status_effect_name, "level":status_effect_level, "chance":apply_chance,
		"target_self":target_self})

	user.add_named_turn_phase("card_end_phase")
