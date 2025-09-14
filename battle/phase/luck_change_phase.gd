extends TurnPhase

class_name LuckChangePhase

var amount:float = 1.0

func start(data:Dictionary[String,Variant]={}):
	super(data)
	target.change_luck(amount)

func get_started_text() -> String:
	return "%s LCK %+d" % [target.combatant_name, amount]
