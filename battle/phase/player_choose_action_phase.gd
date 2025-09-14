extends TurnPhase

class_name PlayerChooseActionPhase

func _input(ev: InputEvent) -> void:
	if not is_started or is_ended:
		return
		
	if ev.is_action_pressed("b"):
		if not g.battle_screen.drawn_cards:
			g.battle_screen.draw_new_cards()
			combatant.add_named_turn_phase("player_choose_card_phase")
			end()
