extends TurnPhase

class_name PlayerEscapePhase


var escaped:bool
var escape_base_chance:float = 1.2

func start(data:Dictionary[String,Variant]={}):
	super(data)
	
func get_started_text() -> String:
	var s:String = "%s tries to escape..." % target.combatant_name
	return s
	

func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if confirmations == 1:
		var success:bool = false
		if g.battle_manager.current_opponent is EnemyCombatant:
			if g.battle_manager.current_opponent.can_escape:
				success = true
		
		# Random
		if success:
			var escape_chance:float = escape_base_chance * (g.player_combatant.luck / g.player_combatant.max_luck)
			if randf() <= escape_base_chance:
				success = true
			else:
				success = false
		
		escaped = success
		if success:
			g.battle_screen.set_text("%s got away." % [target.combatant_name])
		else:
			g.battle_screen.set_text("%s couldn't escape." % [target.combatant_name])
		waiting_for_confirmation = true
	else:
		end()
		if escaped:
			g.battle_manager.end("Escape")
		
		
