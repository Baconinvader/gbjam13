extends TurnPhase

class_name LuckGamePhase

var game_time:float = 3.0

var success_luck_change:float = 10.0

var fail_damage:float = 2.0

func start(data:Dictionary[String,Variant]={}):
	super(data)
	g.battle_screen.start_luck_game(300.0)
	g.battle_screen.luck_game_ended.connect(_on_luck_game_ended)
	
func _on_luck_game_ended(success:bool):
	if success:
		combatant.add_named_turn_phase("luck_change_phase", {"target":target, "amount":success_luck_change})
	else:
		combatant.add_named_turn_phase("damage_phase", {"damage":fail_damage})
	waiting_for_confirmation = true
