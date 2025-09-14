extends TurnPhase

class_name PlayerChooseCardPhase

func start(data:Dictionary[String,Variant]={}):
	super(data)
	g.battle_screen.drawn_card_list_node.allow_selection = true
	
	# Finish the phase once a card is selected
	g.battle_screen.card_selected.connect(_on_battle_screen_card_selected)
	
func _on_battle_screen_card_selected(_card:Card):
	g.battle_screen.drawn_card_list_node.allow_selection = false
	end({})
