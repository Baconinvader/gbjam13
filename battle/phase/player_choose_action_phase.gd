extends TurnPhase

class_name PlayerChooseActionPhase

func _started_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("a"):
		#if not g.battle_screen.drawn_cards:
		var draw_res:bool = g.battle_screen.try_draw_new_cards()
		if draw_res:
			combatant.add_named_turn_phase("player_choose_card_phase")
			end()
		else:
			end()
			
	elif ev.is_action_pressed("b"):
		combatant.add_named_turn_phase("player_luck_recover_phase")
		end()
		
	elif ev.is_action_pressed("select"):
		combatant.add_named_turn_phase("player_escape_phase")
		end()
		
			
	#elif ev.is_action_pressed("debug"):
	#	combatant.do_damage(100)
