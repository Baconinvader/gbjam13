extends Card

class_name HealthToLuckCard

@export var damage:float = 2.0
@export var luck_restore:float = 5.0

func do_use():
	
	user.add_named_turn_phase("damage_phase", {"damage":damage, "target":user})
	user.add_named_turn_phase("luck_change_phase", {"amount":luck_restore, "target":user})
	
	user.add_named_turn_phase("card_end_phase")
