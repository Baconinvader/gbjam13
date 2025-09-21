extends TurnPhase

class_name PlayerChooseCardPhase

var showing_details:bool = false
var currently_discarding:bool = false:
	set(val):
		currently_discarding = val
		allow_card_select = not currently_discarding

func start(data:Dictionary[String,Variant]={}):
	super(data)
	g.battle_screen.drawn_card_list_node.allow_selection = true
	
	Dlg.queue_tut_text("b_choose_card", load("res://dlg/dlg_tut_b_choose_card.dialogue"))
	
	# Finish the phase once a card is selected
	g.battle_screen.card_selected.connect(_on_battle_screen_card_selected)
	g.battle_screen.card_highlighted.connect(_on_battle_screen_card_highlighted)
	
func _on_battle_screen_card_selected(_card:Card):
	g.battle_screen.drawn_card_list_node.allow_selection = false
	end({})
	
func _on_battle_screen_card_highlighted(card:Card):
	pass
		
func _started_input(ev:InputEvent):
	super(ev)
	# Return
	if ev.is_action_pressed("b") and not currently_discarding:
		currently_discarding = true
		g.battle_screen.set_text("%s discards their cards..." % combatant.combatant_name)
		waiting_for_confirmation = true
		

	#elif ev.is_action_pressed("select") and g.battle_screen.drawn_card_list_node.highlighted_card:
	#	showing_details = not showing_details
	#	g.battle_screen.set_card_text(g.battle_screen.drawn_card_list_node.highlighted_card, showing_details)


func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if currently_discarding:
		currently_discarding = false
		g.battle_screen.discard_drawn_cards(true)
		combatant.add_named_turn_phase("player_choose_action_phase")
		end()
