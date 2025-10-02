extends TurnPhase

class_name LuckChangePhase

var amount:float = 1.0

## Amount that was actually restored
var real_restore_amount:float



func start(data:Dictionary[String,Variant]={}):
	super(data)

	var old_luck:float = target.luck
	target.change_luck(amount)
	real_restore_amount = target.luck - old_luck

func get_started_text() -> String:
	return "%s LCK %+d" % [target.combatant_name, real_restore_amount]
