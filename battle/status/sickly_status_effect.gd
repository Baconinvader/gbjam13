extends StatusEffect

class_name SicklyStatusEffect

var damage_mult:float = 1.0

## "Damage" done every turn
## Used so that the Combatant only actually takes damage when accum > 1
var damage_accum:float = 0.0

func update_turns():
	super()
	var damage:float = damage_mult*level
	damage_accum += damage
	var damage_accum_floored:float = floorf(damage_accum)
	
	if damage_accum_floored >= 1.0:
		damage_accum -= damage_accum_floored
		combatant.add_named_turn_phase("damage_phase", {"damage":damage_accum_floored, "target":combatant, "cause":self})
		#combatant.do_damage(damage_accum_floored, self)
