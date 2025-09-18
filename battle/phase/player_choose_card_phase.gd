extends TurnPhase

class_name PlayerChooseCardPhase

var showing_details:bool = false

func start(data:Dictionary[String,Variant]={}):
	super(data)
	g.battle_screen.drawn_card_list_node.allow_selection = true
	
	# Finish the phase once a card is selected
	g.battle_screen.card_selected.connect(_on_battle_screen_card_selected)
	g.battle_screen.card_highlighted.connect(_on_battle_screen_card_highlighted)
	
func _on_battle_screen_card_selected(_card:Card):
	g.battle_screen.drawn_card_list_node.allow_selection = false
	end({})
	
func _on_battle_screen_card_highlighted(card:Card):
	pass
		
func _started_input(ev:InputEvent):
	# Return
	if ev.is_action_pressed("b"):
		g.battle_screen.discard_drawn_cards(true)
		combatant.add_named_turn_phase("player_choose_action_phase")
		end()

	#elif ev.is_action_pressed("select") and g.battle_screen.drawn_card_list_node.highlighted_card:
	#	showing_details = not showing_details
	#	g.battle_screen.set_card_text(g.battle_screen.drawn_card_list_node.highlighted_card, showing_details)
