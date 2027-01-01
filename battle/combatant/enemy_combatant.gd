extends Combatant

class_name EnemyCombatant

var music_name:String = "battle1"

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
	

## Select target to attack
func pick_attack_target() -> Combatant:
	
	var target:Combatant = battle_handler.get_first_opponent_for(self)
	return target


func get_stages() -> Array[Stage]:
	var stages:Array[Stage] = super()
	if just_encountered:
		var ns:CreatureInfoStage = Stage.ms("creature_info")
		stages.append(ns)
	else:
		var target:Combatant = pick_attack_target()
		var ns:AttackStage = Stage.ms("attack_stage", {"attacker":self, "effect_name":"damage_effect", "target":target})
		stages.append(ns)

	var attacker:Combatant
	
	return stages


func calculate_damage_to(target:Actor) -> float:
	return super(target)
