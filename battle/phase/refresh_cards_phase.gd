extends TurnPhase

class_name RefreshCardsPhase


func start(data:Dictionary[String,Variant]={}):
	super(data)
	

func get_started_text() -> String:
	return "%s is out of cards!" % combatant.combatant_name

func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if confirmations == 1:
		g.battle_screen.set_text("Resetting...")
		g.player.deck.reset_available()
		g.player.deck.shuffle_available()
		Sound.play("shuffle", true)
		waiting_for_confirmation = true
		
	else:
		#combatant.add_named_turn_phase("player_choose_action_phase")
		end()
