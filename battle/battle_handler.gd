extends Node

class_name BattleHandler

var combatants:Array[Combatant] = []

var battle_over:bool = false
var first_turn:bool = true

## Get all combatants of a certain side
func get_combatants_of_side(side:String) -> Array[Combatant]:
	var side_combatants:Array[Combatant] = []
	for combatant:Combatant in combatants:
		if combatant.side == side:
			side_combatants.append(combatant)
	return side_combatants
		
## Combatants on all sides
var combatants_dict:Dictionary[String, Array]:get=_get_combatants_dict
func _get_combatants_dict() -> Dictionary[String, Array]:
	var c_dict:Dictionary[String, Array] = {}
	for combatant:Combatant in combatants:
		var arr:Array = c_dict.get(combatant.side, [])
		arr.append(combatant)
		c_dict[combatant.side] = arr
	return c_dict
	
## Get all Combatants that are enemies
var enemies:Array[EnemyCombatant]:get=_get_enemies
func _get_enemies() -> Array[EnemyCombatant]:
	var c_enemies:Array[EnemyCombatant] = []
	for combatant:Combatant in combatants:
		if combatant.side == "Enemy":
			var ec := combatant as EnemyCombatant
			if not ec:
				Err.warn("Expected %s with \"Enemy\" side to be EnemyCombatant")
			else:
				c_enemies.append(ec)
	return c_enemies
	
## Combatant whose turn it is
var current:Combatant = null:get=_get_current,set=_set_current
var _current:Combatant = null:set=_set__current
func _set__current(val:Combatant):
	_current = val
	
func _get_current() -> Combatant:
	return _current
func _set_current(val:Combatant):
	var old_current:Combatant = _current
	var old_current_index:int = _current_index
	_current = val
	_current_index = combatants.find(_current)
	handle_current_set(old_current, old_current_index)
		
var current_index:int:get=_get_current_index,set=_set_current_index
var _current_index:int = -1
func _get_current_index() -> int:
	return _current_index
func _set_current_index(val:int):
	var old_current:Combatant = _current
	var old_current_index:int = _current_index
	_current_index = val
	_current = combatants[_current_index] if _current_index != -1 else null
	handle_current_set(old_current, old_current_index)
signal current_set(old_current:Combatant, old_current_index:int)

## Do any side effects relating to setting/
func handle_current_set(old_current:Combatant, old_current_index:int):
	if old_current:
		first_turn = true
	current_set.emit(old_current, old_current_index)
			
## Shortcut to first Combatant who doesn't share a side
var current_opponent:Combatant:get=_get_first_opponent
func _get_first_opponent() -> Combatant:
	if not _current:
		return null
	for combatant:Combatant in combatants:
		if combatant.side != _current.side:
			return combatant
	return null
	
## First Combatant which doesn't share a side with given Combatant
func get_first_opponent_for(combatant:Combatant) -> Combatant:
	for check_combatant:Combatant in combatants:
		if check_combatant.side != combatant.side:
			return check_combatant
	return null

## Shortcut to name of current Combatant
var current_name:String:
	get: return _current.combatant_name if _current else ""
	
## Shortcut to name of current opponent
var current_opponent_name:String:
	get: return current_opponent.combatant_name if current_opponent else ""
			

func add_combatant(combatant:Combatant):
	if combatant in combatants:
		Err.err("Attempted to add Combatant %s to BattleHandler, but it was already in combatants list" % combatant)
		return
	combatants.append(combatant)
	combatant.died.connect(_on_combatant_died)
	current = current

	combatant_added.emit(combatant)
signal combatant_added(combatant:Combatant)

func remove_combatant(combatant:Combatant):
	if not combatant in combatants:
		Err.err("Attempted to remove Combatant %s from BattleHandler, but it wasn't in combatants list" % combatant)
		return
	combatants.erase(combatant)
	combatant.died.disconnect(_on_combatant_died)
	if current == combatant:
		if combatants:
			current_index = current_index
		else:
			current_index = current_index-1
	else:
		current = current
		
	combatant_removed.emit(combatant)
signal combatant_removed(combatant:Combatant)
	
func _on_combatant_died(combatant:Combatant):
	remove_combatant(combatant)
	# Check if there's only one side left
	var sides:Array = combatants_dict.keys()
	if sides.size() == 1:
		end()		

## End the battle.
## Called when only one side left
func end(winner_override:String=""):
	var sides:Array = combatants_dict.keys()
	
	battle_over = true
	for combatant:Combatant in combatants.duplicate():
		remove_combatant(combatant)
		
	ended.emit(winner_override if winner_override else sides[0])
		
## Emit when only one side remains
signal ended(winning_side:String)
	
## Call to actually start the battle
func start():
	first_turn = true
	
	# Start music
	for combatant:Combatant in combatants:
		var enemy_combatant:EnemyCombatant = combatant as EnemyCombatant
		if enemy_combatant:
			Sound.play_music(enemy_combatant.music_name)
	
	battle_over = false
	for combatant:Combatant in combatants:
		combatant.battle_handler = self
	started.emit()

signal started()
	
## Set current turn Combatant to next Combatant
## From DOTD merge
## Unused ATM instead of implicitly setting via stages
#func start_next_turn():
#	if not current:
#		current_index = 0
#	else:
#		first_turn = false
#		current_index = (_current_index + 1) % combatants.size()
		
#	current.turn_ended.connect(_on_current_turn_ended, CONNECT_ONE_SHOT)
#	current.start_turn()
	
#func _on_current_turn_ended(_combatant:Combatant):
#	start_next_turn()
	

func _ready() -> void:
	first_turn = true
	g.stage_manager.stage_started.connect(_on_stage_manager_stage_started)
	
	
func _on_stage_manager_stage_started(stage:Stage):
	# See if we need to change turn
	if not stage.actor is Combatant:
		return
	if not stage.actor in combatants:
		return
	if stage.parent:
		return
		
	if stage.actor != current:
		current = stage.actor
	
func _exit_tree() -> void:
	if combatants:
		Err.err("BattleHandler exiting tree with Combatants remaining")
