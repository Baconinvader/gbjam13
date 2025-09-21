extends Card

class_name HealCard

@export var heal_amount:float = 1.0

func do_use():
	
	user.add_named_turn_phase("heal_phase", {"heal_amount": heal_amount })
	user.add_named_turn_phase("card_end_phase")
