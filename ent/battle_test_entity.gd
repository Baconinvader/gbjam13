extends Entity

class_name BattleTestEntity

func interact():
	super()
	var battle_screen:BattleScreen = Screen.create_from_name("battle_screen")
	
	var en1 = EnemyCombatant.create_from_name("com_test")
	
	battle_screen.setup_combatants([en1])
	battle_screen.start()
