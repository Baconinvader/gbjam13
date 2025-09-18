extends TurnPhase

class_name DamagePhase

## Damage to do
var damage:float = 2.0
## What caused the damage
var cause:Object = null

func start(data:Dictionary[String,Variant]={}):
	super(data)
	target.do_damage(damage)

func get_started_text() -> String:
	var s:String = ""
	if cause:
		var cause_name:String = ""
		if cause is StatusEffect:
			cause_name = cause.pretty_name
		elif cause is Combatant:
			cause_name = cause.combatant_name
		elif cause is Card:
			cause_name = cause.suit_card_name
		if cause_name:
			s += "%s inflicts %d damage.\n" % [cause_name, damage]
		
	s += "%s HP -%d" % [target.combatant_name, target.calc_damage(damage,cause) ]
	return s
