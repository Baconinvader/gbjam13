extends Node

class_name Combatant

const COMBATANT_BASE_PATH:String = "res://battle/combatant/"

@export var combatant_name:String = "Combatant"

@export var max_health:float = 2.0:set=_set_max_health
func _set_max_health(val:float):
	max_health = val
	health = minf(health,max_health)

var health:float = max_health:set=_set_health
func _set_health(val:float):
	health = val
	if health <= 0.0:
		die()

## Added to damage
@export var base_damage:float = 1.0
var damage:float:get=_get_damage
func _get_damage() -> float:
	return base_damage
	
## Subtracted from damage
@export var base_defence:float = 0.0
var defence:float:get=_get_base_defence
func _get_base_defence() -> float:
	return base_defence
	
@export var side:String = "Enemy"
	
## Since we reparent the Combatant for battles, we have to move it back after
var old_owner:Node = null
func _ready() -> void:
	if old_owner:
		Err.warn("Combatant %s already had old_owner: %s" % [self, old_owner])
	old_owner = get_parent()
	

## Phases used in this Combatant's turn, set via add_turn_phase/add_named_turn_phase
## When list depleted, turn ends
var turn_phases:Array[TurnPhase] = []

var current_phase:TurnPhase = null

func die():
	# Phases removed in _on_battle_manager_combatant_removed
	info_updated.emit()
	died.emit(self)
signal died(combatant:Combatant)

func change_health(amount:float):
	info_updated.emit()
	health += amount
	health = clampf(health, 0.0, max_health)

## Do damage to this Combatant
## Damage should be precalculated
func do_damage(amount:float):
	amount = maxf(0.0, amount-defence)
	change_health(-amount)
	
func start_turn():
	# Sanity check
	for child:Node in get_children():
		if child is TurnPhase and not child.is_queued_for_deletion():
			Err.err("Combatant %s started turn with existing TurnPhase %s" % [self, child])
	if not turn_phases.is_empty():
		Err.err("Combatant %s started turn with existing items in turn_phases: %d" % turn_phases.size())
		
	do_turn_phases()
		
	turn_started.emit(self)
	info_updated.emit()
	
## Called when the BattleManager this Combatant is added to starts
## Override as required.
## NOT called via signal
func _on_battle_started():
	g.battle_manager.combatant_removed.connect(_on_battle_manager_combatant_removed)
	
func _on_battle_manager_combatant_removed(combatant:Combatant):
	# Clear phases
	if combatant == self:
		clear_turn_phases()
	
	
## Create new TurnPhases here
## Override as required but made sure to call super
func do_turn_phases():
	if not turn_phases:
		# No phases, exit immediately
		print("no phases for %s" % self)
		turn_ended.emit(self)
	
## Add a new TurnPhase
func add_turn_phase(new_phase:TurnPhase):
	if new_phase.get_parent():
		Err.err("Expected new Phase %s to have no parent" % new_phase)
		return
		
	var start_phases_now:bool = turn_phases.is_empty()
	
	add_child(new_phase)
		
	turn_phases.append(new_phase)
	new_phase.ended.connect(_on_turn_phase_ended, CONNECT_ONE_SHOT)
	new_phase.started.connect(_on_turn_phase_started, CONNECT_ONE_SHOT)
	
	if start_phases_now:
		# So we have a chance to add all the TurnPhases
		start_turn_phases.call_deferred()
		
## Called (deferred) by add_turn_phase
func start_turn_phases():
	if not turn_phases:
		Err.err("start_turn_phases called with empty turn_phases list")
		return
		
	if turn_phases[0].is_started:
		# Expected behaviour as start_turn_phases called deferred
		# Well not really as should only be called when turn_phases empty 
		Err.warn("start_turn_phases called while TurnPhase %s was already started" % turn_phases[0])
		return
		
	turn_phases[0].start()
	
## Like add_turn_phase but used names for convinience
func add_named_turn_phase(phase_name:String, start_data:Dictionary[String,Variant]={}):
	var new_phase:TurnPhase = TurnPhase.create_from_name(phase_name, start_data)
	add_turn_phase(new_phase)
	
func _on_turn_phase_started(phase:TurnPhase, _pass_data:Dictionary[String,Variant]={}):
	phase_started.emit(phase)
signal phase_started(phase:TurnPhase)
	
## Called automatically. Starts the next phase or ends the turn
func _on_turn_phase_ended(phase:TurnPhase, pass_data:Dictionary[String,Variant]={}):
	var phase_index:int = turn_phases.find(phase)
	if phase_index != 0:
		Err.warn("Unexpected index for ending TurnPhase %s: %d" % [phase, phase_index])
	turn_phases.remove_at(phase_index)
	phase_ended.emit(phase)
	phase.queue_free()
	
	if not g.battle_manager.battle_over and health:
		if phase_index >= turn_phases.size():
			# No more phases
			turn_ended.emit(self)
		else:
			var next_phase:TurnPhase = turn_phases[phase_index]
			next_phase.prev_phase_data = pass_data
			next_phase.start({})
	else:
		clear_turn_phases()
	
signal phase_ended(phase:TurnPhase)

## Print when died or when battle ended
func clear_turn_phases():
	for existing_phase:TurnPhase in turn_phases:
		existing_phase.queue_free()
	turn_phases.clear()

func reset():
	health = max_health
	clear_turn_phases()

signal turn_started(combatant:Combatant)
signal turn_ended(combatant:Combatant)

## Emitted when any info changes about the Combatant changes, used by CombatantView
signal info_updated()

static func create_from_name(combatant_name:String) -> Combatant:
	var combatant_path:String = "%s%s.tscn" % [COMBATANT_BASE_PATH, combatant_name]
	if not ResourceLoader.exists(combatant_path):
		Err.err("No Combatant found with scene path %s" % combatant_path)
		
	var combatant_scene:PackedScene = load(combatant_path)
	
	var combatant:Combatant = combatant_scene.instantiate()
	return combatant
