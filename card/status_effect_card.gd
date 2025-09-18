extends Card

class_name StatusEffectCard

## Name of StatusEffect to apply
@export var status_effect_name:String

## Level of StatusEffect to apply
@export var status_effect_level:int = 1

## Chance of successfully applying StatusEffect
@export_range(0.0, 1.0, 0.05) var apply_chance:float = 1.0

func do_use():
	user.add_named_turn_phase("status_effect_phase", {
		"status_effect":status_effect_name, "level":status_effect_level, "chance":apply_chance})

	user.add_named_turn_phase("card_end_phase")
