extends Card

class_name SicklyCard

@export var damage:float = 1.0

func do_use():
	
	user.add_named_turn_phase("damage_phase", {"damage":damage})
	user.add_named_turn_phase("card_end_phase")
