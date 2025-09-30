extends Combatant

class_name EnemyCombatant

const ENEMY_CONTESTANT_BASE_PATH:String = "res://battle/enemy/"

## Chance of Combatant starting luck test phase
@export_range(0,1,0.1) var luck_test_chance:float = 0.2

## Experience gained on winning
@export_range(0,20,1.0) var win_experience:float = 10
@export_range(0,5,1.0) var win_experience_variance:float = 0.0

## Money gained on winning
@export_range(0,20,1.0) var win_money:float = 3
@export_range(0,5,1.0) var win_money_variance:float = 0.0

## Name of music track to play on encounter
@export var music_name:String = "battle3"

@export var can_escape:bool = true

func do_turn_phases():
	if g.battle_screen.turn_card and g.battle_screen.drawn_cards:
		var r:float = randf()
		if r <= luck_test_chance:
			add_named_turn_phase("luck_test_phase")
		else:
			add_named_turn_phase("attack_phase", {"damage":damage})
	else:
		add_named_turn_phase("attack_phase", {"damage":damage})
	super()

static func create_from_name(enemy_name:String) -> Combatant:
	var enemy_path:String = "%s%s.tscn" % [ENEMY_CONTESTANT_BASE_PATH, enemy_name]
	if not ResourceLoader.exists(enemy_path):
		Err.err("No EnemyCombatant found with scene path %s" % enemy_path)
		
	var enemy_scene:PackedScene = load(enemy_path)
	
	var combatant:Combatant = enemy_scene.instantiate()
	return combatant
