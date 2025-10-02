extends TurnPhase

class_name LuckGamePhase

var game_time:float = 3.0

var success_luck_change:float = 10.0

var fail_damage:float = 2.0

## Set in _on_luck_game_ended
var game_success:bool

func start(data:Dictionary[String,Variant]={}):
	super(data)
	g.battle_screen.luck_game_ended.connect(_on_luck_game_ended)
	g.battle_screen.make_effect("circle_effect", g.battle_screen.get_effect_marker_pos("luck_timer"))
	
func _on_luck_game_ended(success:bool, chosen_card:Card):
	game_success = success
	waiting_for_confirmation = true
	
	var text:String
	if game_success:
		text = "%s chooses the correct card!\\n%s" % [target.combatant_name, chosen_card.suit_card_name]
		text += "\n%s regains their luck!" % [target.combatant_name]
	else:
		if chosen_card:
			text = "%s chooses an incorrect card!\\n%s" % [target.combatant_name, chosen_card.suit_card_name]
		else:
			text = "%s fails to chose a card..." % [target.combatant_name]
			
		text += "\n%s is punished" % [target.combatant_name]
	g.battle_screen.set_text(text)
	
func _started_input(ev:InputEvent):
	super(ev)
	


func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if confirmations == 1:
		Dlg.queue_tut_text("b_luck_game", load("res://dlg/dlg_tut_b_luck_game.dialogue"))
	
		g.battle_screen.set_text("Select a card with\\nLuck Cost > %d" % g.battle_screen.last_turn_card.use_cost)
		g.battle_screen.start_luck_game(game_time)
		waiting_for_confirmation = true
		
	elif confirmations == 2:
		if game_success:
			combatant.add_named_turn_phase("luck_change_phase", {"target":target, "amount":success_luck_change})
		else:
			combatant.add_named_turn_phase("damage_phase", {"damage":fail_damage})
		waiting_for_confirmation = true
		
	else:
		end()
