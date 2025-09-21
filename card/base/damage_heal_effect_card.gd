extends StatusEffectCard

class_name DamageHealEffectCard

@export var damage:float = 0.0:
	set(val):
		damage = val
		description = update_description()

@export var heal_amount:float = 0.0:
	set(val):
		heal_amount = val
		description = update_description()

@export var self_heal:bool = false
@export var opponent_heal:bool = false

@export var self_damage:bool = false
@export var opponent_damage:bool = false
	
var heal_target:Combatant:
	get():
		var opp:Combatant = g.battle_manager.current_opponent if g.battle_manager else null
		var ht:Combatant = user if target_self else opp
		if self_heal: ht = user
		if opponent_heal: ht = opp
		return ht

var damage_target:Combatant:
	get():
		var opp:Combatant = g.battle_manager.current_opponent if g.battle_manager else null
		var dt:Combatant = user if target_self else opp
		if self_damage: dt = user
		if opponent_damage: dt = opp
		return dt

func update_description() -> String:
	var s:String = ""
	if heal_amount > 0:
		if s: s += ". "
		s += "User: " if heal_target == user else "Target: "
		s += "%+d HP" % heal_amount
		
	if damage:
		if s: s += ". "
		s += "%d damage" % damage
		s += "to user" if damage_target == user else "to target"
		
	if status_effect_name:
		var status_s:String = super()
		if s: s += ". "
		s += status_s
		
	return s



func do_use():
	
	
	
	
	if heal_amount > 0:
		user.add_named_turn_phase("heal_phase", {"heal_amount": heal_amount, "target":heal_target })
	
	if damage > 0:
		user.add_named_turn_phase("damage_phase", {"damage": maxf((user.damage-1)+damage, 0.0), "target":damage_target })
	
	if status_effect_name:
		super()
	else:
		user.add_named_turn_phase("card_end_phase")
