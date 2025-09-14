extends TurnPhase

class_name DamagePhase

var damage:float = 2.0

func start(data:Dictionary[String,Variant]={}):
	super(data)
	target.do_damage(damage)

func get_started_text() -> String:
	return "%s HP -%d" % [target.combatant_name, damage]
