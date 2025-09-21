extends TurnPhase

class_name RefreshCardsPhase


@export var damage_cost:float = 1.0
@export var luck_cost:float = 2.0



func start(data:Dictionary[String,Variant]={}):
	super(data)
	

func get_started_text() -> String:
	return "%s is out of cards!" % combatant.combatant_name

func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if confirmations == 1:
		g.battle_screen.set_text("%s is forced to reset their deck..." % combatant.combatant_name)
		g.player.deck.reset_available()
		g.player.deck.shuffle_available()
		Sound.play("shuffle", true)
		waiting_for_confirmation = true
		
	#elif confirmations == 2:
	#	g.battle_screen.set_text("%s is ..." % combatant.combatant_name)
		
	else:
		#combatant.add_named_turn_phase("player_choose_action_phase")
		if not is_zero_approx(damage_cost): combatant.add_named_turn_phase("damage_phase", {"damage":damage_cost, "target":combatant})
		if not is_zero_approx(luck_cost): combatant.add_named_turn_phase("luck_change_phase", {"amount":-luck_cost, "target":combatant})
		
		end()
