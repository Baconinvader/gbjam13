extends StatusEffect

class_name FreshStatusEffect

var health_mult:float = 1.0

## "Health" stored every turn
## Used so that the Combatant only actually recovers health when accum > 1
var health_accum:float = 0.0

func update_turns():
	super()
	var health:float = health_mult*level
	health_accum += health
	var health_accum_floored:float = floorf(health_accum)
	
	if health_accum_floored >= 1.0:
		health_accum -= health_accum_floored
		combatant.add_named_turn_phase("heal_phase", {"heal_amount":health_accum_floored, "target":combatant, "cause":self})
		#combatant.do_damage(damage_accum_floored, self)
