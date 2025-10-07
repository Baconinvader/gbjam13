extends Card

class_name LuckRestoreCard

@export var restore_amount:float = 1.0

func do_use():
	#user.add_named_turn_phase("text_phase", {
	#	lines = ["%s tries to restore %d LUCK" % [user.combatant_name, restore_amount]]
	#})
	user.add_named_turn_phase("luck_restore_phase", {"restore_amount": restore_amount, "target":user})
	user.add_named_turn_phase("card_end_phase")
