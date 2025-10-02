extends Card

class_name DamageCard

@export var damage:float = 1.0

func do_use():
	
	user.add_named_turn_phase("card_attack_phase", {"damage": maxf((user.damage-1)+damage, 0.0) })
	user.add_named_turn_phase("card_end_phase")
