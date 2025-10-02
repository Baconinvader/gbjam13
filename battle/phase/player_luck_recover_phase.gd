extends TurnPhase

class_name PlayerLuckRecoverPhase

## Set in start
var amount:float



func start(data:Dictionary[String,Variant]={}):
	super(data)
	
	if g.player_combatant.max_luck <= 10:
		amount = 5
	elif g.player_combatant.max_luck <= 20:
		amount = 7
	elif g.player_combatant.max_luck <= 25:
		amount = 9
	else:
		amount = 10
	

func get_started_text() -> String:
	return "%s takes a moment to recover..." % [target.combatant_name]


func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if confirmations == 1:
		var old_luck:float = target.luck
		target.change_luck(amount)
		var luck_diff:float = target.luck - old_luck
		g.battle_screen.set_text("Recovered %d LUCK." % luck_diff)
		waiting_for_confirmation = true
	else:
		end()
