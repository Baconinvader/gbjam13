extends Entity

class_name BattleTestEntity

func interact():
	super()
	#var battle_screen:BattleScreen = g.main.start_screen(load("res://ui/screens/battle_screen.tscn"))
	
	var en1 = EnemyCombatant.create_from_name("test_enemy_combatant")
	
	#battle_screen.setup_combatants([en1])
	#battle_screen.start()

	var battle_screen:BattleScreen = g.main.start_screen(load("res://ui/screens/battle_screen.tscn"))
	battle_screen.setup_combatants([g.player.party_member, en1])
