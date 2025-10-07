extends TurnPhase

class_name HealPhase

## Health to restore
var heal_amount:float = 2.0

## Amount that was actually restored
var real_heal_amount:float

func start(data:Dictionary[String,Variant]={}):
	super(data)
	var old_health:float = target.health
	g.battle_screen.make_effect("heal_effect", g.battle_screen.get_combatant_effect_pos(target))
	target.change_health(heal_amount)
	real_heal_amount = target.health - old_health

func get_started_text() -> String:
	var s:String = "%s heals..." % target.combatant_name
	return s
	

func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if confirmations == 1:
		g.battle_screen.set_text("%s HP +%d" % [target.combatant_name, real_heal_amount])
		waiting_for_confirmation = true
	else:
		end()
