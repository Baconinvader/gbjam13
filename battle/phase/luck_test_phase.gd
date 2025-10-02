extends TurnPhase

class_name LuckTestPhase

var base_chance:float = 1.0

func start(data:Dictionary[String,Variant]={}):
	g.battle_screen.make_effect("diamond_effect", g.battle_screen.get_effect_marker_pos("player"))
	super(data)
	


func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if confirmations == 1:
		var chance:float = 1.0# base_chance * (1.0 - (target.luck / target.max_luck))
		if randf() <= chance:
			g.battle_screen.set_text("%s fails!" % g.battle_manager.current_opponent_name)
			combatant.add_named_turn_phase("luck_game_phase", {"target":g.battle_manager.current_opponent})
		else:
			g.battle_screen.set_text("%s succeeds!" % g.battle_manager.current_opponent_name)
			
		waiting_for_confirmation = true
	else:
		end()
		
