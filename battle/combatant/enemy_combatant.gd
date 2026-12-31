extends Combatant

class_name EnemyCombatant

func _set_entity(val:Entity):
	if val == entity:
		return
	super(val)
		#TODO implement proper
		#if combatant is EnemyCombatant:
		#	win_experience = combatant.win_experience + randf_range(0, combatant.win_experience_variance)
		#	win_money = combatant.win_money + randf_range(0, combatant.win_money_variance)
			
		#else:
		#	Err.warn("Unexpected non-enemy Combatant %s for Enemy %s" % [combatant, self])
	
