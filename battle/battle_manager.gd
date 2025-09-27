extends Node

class_name BattleManager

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
			c_enemies.append(combatant)
	return c_enemies
	
var current:Combatant = null:get=_get_current,set=_set_current
var _current:Combatant = null:set=_set__current
func _set__current(val:Combatant):
	if _current:
		_current.phase_started.disconnect(_on_phase_started)
		_current.phase_ended.disconnect(_on_phase_ended)
	_current = val
	if _current:
		_current.phase_started.connect(_on_phase_started)
		_current.phase_ended.connect(_on_phase_ended)
	
func _get_current() -> Combatant:
	return _current
func _set_current(val:Combatant):
	_current = val
	_current_index = combatants.find(_current)
	current_set.emit()
		
var current_index:int:get=_get_current_index,set=_set_current_index
var _current_index:int = -1
func _get_current_index() -> int:
	return _current_index
func _set_current_index(val:int):
	_current_index = val
	_current = combatants[_current_index] if _current_index != -1 else null
	current_set.emit()
signal current_set()
			
## Shortcut to first Combatant who doesn't share a side
var current_opponent:Combatant:get=_get_first_opponent
func _get_first_opponent() -> Combatant:
	if not _current:
		return null
	for combatant:Combatant in combatants:
		if combatant.side != _current.side:
			return combatant
	return null

## Shortcut to name of current Combatant
var current_name:String:
	get: return _current.combatant_name if _current else ""
	
## Shortcut to name of current opponent
var current_opponent_name:String:
	get: return current_opponent.combatant_name if current_opponent else ""
			
# Current TurnPhase of current Combatant
var current_phase:TurnPhase:get=_get_current_phase
func _get_current_phase() -> TurnPhase:
	if not _current:
		return null
	return _current.current_phase
	

func add_combatant(combatant:Combatant):
	if combatant in combatants:
		Err.err("Attempted to add Combatant %s to BattleManager, but it was already in combatants list" % combatant)
		return
	combatants.append(combatant)
	combatant.died.connect(_on_combatant_died)
	current = current
	
	if is_instance_valid(combatant.old_owner):
		combatant.old_owner.remove_child(combatant)
	add_child(combatant)
	combatant_added.emit(combatant)
signal combatant_added(combatant:Combatant)

func remove_combatant(combatant:Combatant):
	if not combatant in combatants:
		Err.err("Attempted to remove Combatant %s from BattleManager, but it wasn't in combatants list" % combatant)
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
		
	remove_child(combatant)
	if is_instance_valid(combatant.old_owner):
		combatant.old_owner.add_child(combatant)
		combatant.reset()
	else:
		combatant.queue_free()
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
	g.time_since_last_battle = 0
	# Start music
	for combatant:Combatant in combatants:
		var enemy_combatant:EnemyCombatant = combatant as EnemyCombatant
		if enemy_combatant:
			Sound.play_music(enemy_combatant.music_name)
	
	battle_over = false
	for combatant:Combatant in combatants:
		combatant._on_battle_started()
	started.emit()
	%battle_manager.start_next_turn()
	
signal started()
	
## Set current turn Combatant to next Combatant
func start_next_turn():
	if not current:
		current_index = 0
	else:
		first_turn = false
		current_index = (_current_index + 1) % combatants.size()
		
	current.turn_ended.connect(_on_current_turn_ended, CONNECT_ONE_SHOT)
	current.start_turn()
	
func _on_current_turn_ended(_combatant:Combatant):
	start_next_turn()
	
func _on_phase_started(phase:TurnPhase):
	current_phase_started.emit(phase)
signal current_phase_started(phase:TurnPhase)
	
func _on_phase_ended(phase:TurnPhase):
	current_phase_ended.emit(phase)
signal current_phase_ended(phase:TurnPhase)
		
func _ready() -> void:
	if g.battle_manager:
		Err.err("g.battle_manager was not null when new BattleManager made ready")
	else:
		g.battle_manager = self
	
func _exit_tree() -> void:
	if combatants:
		Err.err("BattleManager exiting tree with Combatants remaining")
	for remaining_child:Node in get_children():
		if remaining_child is Combatant and not remaining_child.is_queued_for_deletion():
			Err.err("BattleManager exiting tree with Combatant child %s" % remaining_child)
		
		
	if g.battle_manager == self:
		g.battle_manager = null
	else:
		Err.err("BattleManager was not g.battle_manager when it exited tree")
	
		
