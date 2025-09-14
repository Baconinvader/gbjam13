extends Combatant

class_name EnemyCombatant

const ENEMY_CONTESTANT_BASE_PATH:String = "res://battle/enemy/"

func do_turn_phases():
	add_named_turn_phase("luck_test_phase")
	#add_named_turn_phase("damage_phase", {"damage":damage})
	super()

static func create_from_name(enemy_name:String) -> Combatant:
	var enemy_path:String = "%s%s.tscn" % [ENEMY_CONTESTANT_BASE_PATH, enemy_name]
	if not ResourceLoader.exists(enemy_path):
		Err.err("No EnemyCombatant found with scene path %s" % enemy_path)
		
	var enemy_scene:PackedScene = load(enemy_path)
	
	var combatant:Combatant = enemy_scene.instantiate()
	return combatant
