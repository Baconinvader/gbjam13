extends Node

class_name Combatant

const COMBATANT_BASE_PATH:String = "res://battle/combatant/"
@export var combatant_icon_base_path:String = "res://res/gfx/ent/enemy/battle_icons/"
@export var combatant_small_icon_base_path:String = "res://res/gfx/ent/enemy/"

@export var combatant_name:String = "Combatant"

## If set, overrides the default icon
@export var icon_override:Texture2D=null:set=_set_icon_override
func _set_icon_override(val:Texture2D):
	icon_override = val
	if icon_override:
		icon = icon_override
	else:
		icon = get_default_icon(false) if is_node_ready() else icon
var icon:Texture2D = null

## If set, overrides the default icon
@export var small_icon_override:Texture2D=null:set=_set_small_icon_override
func _set_small_icon_override(val:Texture2D):
	small_icon_override = val
	if small_icon_override:
		small_icon = small_icon_override
	else:
		small_icon = get_default_icon(true) if is_node_ready() else icon
var small_icon:Texture2D = null

## Get the default icon for a card at the icons path
func get_default_icon(small:bool=false) -> Texture2D:
	var scene_path_name:String = scene_file_path
	var scene_file_name:String = scene_path_name.get_file()
	var scene_name:String = scene_file_name.get_basename()
	
	var icon_path:String 
	if small:
		icon_path = "%s%s.tres" % [combatant_small_icon_base_path, scene_name]
		if not ResourceLoader.exists(icon_path):
			# Attempt to load from frames
			var enemy_name:String = scene_name.trim_suffix("_combatant")
			var enemy_frames_name:String = enemy_name+"_frames"
			icon_path = "%s%s.tres" % [combatant_small_icon_base_path, enemy_frames_name]
	else:	
		icon_path = "%s%s.tres" % [combatant_icon_base_path, scene_name]
	
	if not ResourceLoader.exists(icon_path):
		Err.warn("No Combatant icon found with resource path %s, defaulting to fallback" % icon_path, 0)
		icon_path = "res://res/gfx/card/icons/fallback_icon.tres"
		
	var combatant_icon_res = load(icon_path)
	var combatant_icon:Texture2D
	if combatant_icon_res is SpriteFrames:
		combatant_icon = combatant_icon_res.get_frame_texture("default", 0)
	else:
		combatant_icon = combatant_icon_res
	return combatant_icon


@export_range(0,20,1.0) var max_health:float = 2.0:set=_set_max_health
func _set_max_health(val:float):
	max_health = val
	health = minf(health,max_health)

var health:float = max_health:set=_set_health
func _set_health(val:float):
	var old_val:float = health
	health = val
	if health <= 0.0:
		die()
## Emitted whenever health value set
signal health_set(old_health:float)

## Added to damage
@export_range(0,10,1.0) var base_damage:float = 1.0
var damage:float:get=_get_damage
func _get_damage() -> float:
	var dmg:float = base_damage
	for eff:StatusEffect in status_effects: dmg = eff.modify_damage(dmg)
	return maxf(0.0,dmg)
	
## Subtracted from damage
@export_range(0,5,1.0) var base_defence:float = 0.0
var defence:float:get=_get_base_defence
func _get_base_defence() -> float:
	var def:float = base_defence
	for eff:StatusEffect in status_effects: def = eff.modify_defence(def)
	return def # You CAN have neg defense
	
@export_range(0,1,0.05) var base_accuracy:float = 1.0
## Chance of an attack being successful
var accuracy:float:get=_get_accuracy
func _get_accuracy() -> float:
	var acc:float = base_accuracy
	for eff:StatusEffect in status_effects: acc = eff.modify_accuracy(acc)
	return clamp(acc,0.0,1.0)
	
@export var side:String = "Enemy"
	
## Since we reparent the Combatant for battles, we have to move it back after
var old_owner:Node = null
func _ready() -> void:
	icon_override = icon_override
	small_icon_override = small_icon_override
	if old_owner:
		Err.warn("Combatant %s already had old_owner: %s" % [self, old_owner])
	old_owner = get_parent()
	reset()

## Phases used in this Combatant's turn, set via add_turn_phase/add_named_turn_phase
## When list depleted, turn ends
var turn_phases:Array[TurnPhase] = []

var current_phase:TurnPhase = null

## StatusEffect objects currently applied to Combatant
## Use add_status_effect to add to list
## Use StatusEffect.end() to remove (or remove_status_effect to remove without ending)
var status_effects:Array[StatusEffect] = []
@onready var status_effects_node:Node = %status_effects

## Emitted whenever status effects list changed
## Only one of added_status_effect and removed_status_effect should be set
signal status_effects_changed(added_status_effect:StatusEffect, removed_status_effect:StatusEffect)

## Emitted when one of the StatusEffects this Combatant has changes it's number of turns
## The StatusEffect in question isn't passed in for now because I CBA and it's only used to
## update views
signal status_effect_turns_changed(old_turns:int)

func die():
	# Phases removed in _on_battle_manager_combatant_removed
	info_updated.emit()
	died.emit(self)
signal died(combatant:Combatant)

func change_health(amount:float):
	info_updated.emit()
	health += amount
	if amount > 0.0:
		Sound.play("heal", true)
	health = clampf(health, 0.0, max_health)

## Amount of damage this Combatant would take from a given resource
func calc_damage(amount:float, cause:Object=null):
	return maxf(0.0, amount-defence)

## Do damage to this Combatant
## Damage should be precalculated
func do_damage(amount:float, cause:Object=null):
	amount = calc_damage(amount, cause)
	change_health(-amount)
	if g.battle_manager:
		Sound.play("damage_battle")
	else:
		Sound.play("damage")
	
func start_turn():
	# Sanity check
	for child:Node in get_children():
		if child is TurnPhase and not child.is_queued_for_deletion():
			Err.err("Combatant %s started turn with existing TurnPhase %s" % [self, child])
	if not turn_phases.is_empty():
		Err.err("Combatant %s started turn with existing items in turn_phases: %d" % turn_phases.size())
		
	# Add turn phases from effects here
	for status_effect:StatusEffect in status_effects:
		status_effect.update_turns()
		
	if g.battle_manager.first_turn:
		var start_text:String = "%s blocks the way.\\n(%d HP)" % [g.battle_manager.current_opponent_name, g.battle_manager.current_opponent.max_health]
		add_named_turn_phase("text_phase", {
			"lines":[start_text]
		})
		
	if health:
		if randf() <= accuracy:
			do_turn_phases()
			
		else:
			add_named_turn_phase("attack_fail_phase")
		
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
	
## Add a StatusEffect to this Combatant and start it
func add_status_effect(status_effect:StatusEffect) -> bool:
	if status_effect in status_effects:
		Err.err("StatusEffect %s already in %s StatusEffect list" % [status_effect, self] )
		return false
		
	status_effect.combatant = self
	status_effects.append(status_effect)
	status_effects_node.add_child(status_effect)
	status_effect.start()
	status_effect.turns_changed.connect(_on_status_effect_turns_changed)
	
	# TODO implement with static effects
	#Effect.make_detailed_effect(status_effect.icon_tex, self.global_position, null, -1.0, Vector2.ZERO, Vector2.ZERO, Color.WHITE, Color(1.0, 1.0, 1.0, 0.5), false)
	
	status_effects_changed.emit(status_effect, null)
	return true
	
func _on_status_effect_turns_changed(old_turns:int):
	status_effect_turns_changed.emit(old_turns)
	
## Whether or not a status effect can be added (e.g. due to max level being reached)
## Add to as required
func can_add_status_effect(status_effect:StatusEffect) -> bool:
	var existing_lvl:int = get_named_status_effect_level(status_effect.status_effect_name)
	if existing_lvl + status_effect.level > status_effect.max_level:
		if existing_lvl >= status_effect.max_level:
			return false
	return true
	
## Try to add a status effect, returns if successful
func try_add_status_effect(status_effect:StatusEffect) -> bool:
	if not can_add_status_effect(status_effect):
		return false
	
	var existing_lvl:int = get_named_status_effect_level(status_effect.status_effect_name)
	var new_level = mini(status_effect.max_level-existing_lvl, status_effect.level)
	if new_level != status_effect.level:
		status_effect.level = new_level
	
	return add_status_effect(status_effect)
	
## Remove a StatusEffect from this Combatant (without ending it)
## Called by StatusEffect.end
func remove_status_effect(status_effect:StatusEffect):
	if not status_effect in status_effects:
		Err.err("StatusEffect %s not in %s StatusEffect list" % [status_effect, self] )
		return
		
	status_effects.erase(status_effect)
	status_effects_changed.emit(null, status_effect)
	status_effect.removed.emit(status_effect)
	status_effect.turns_changed.disconnect(_on_status_effect_turns_changed)
	status_effect.queue_free.call_deferred()
	
## Add a StatusEffect with a given name and level
func add_named_status_effect(status_effect_name:String, status_effect_level:int) -> bool:
	var new_effect:StatusEffect = StatusEffect.from_data(status_effect_name, status_effect_level)
	return add_status_effect(new_effect)
	

	
## Whether or not a StatusEffect can be added to the status effect list
## Override as required
func can_add_named_status_effect(status_effect_name:String, status_effect_level:int) -> bool:
	var lvl:int = get_named_status_effect_level(status_effect_name)
	if lvl == 0:
		return true
	else:
		var first_effect:StatusEffect = get_named_status_effect(status_effect_name)
		if lvl >= first_effect.max_level:
			return false
		return true
		
## Try to add a status effect, returns if successful
func try_add_named_status_effect(status_effect_name:String, status_effect_level:int) -> bool:
	if not can_add_named_status_effect(status_effect_name, status_effect_level):
		return false
	
	var first_effect:StatusEffect = get_named_status_effect(status_effect_name)
	if first_effect:
		var existing_lvl:int = get_named_status_effect_level(status_effect_name)
		var new_level = mini(first_effect.max_level-existing_lvl, status_effect_level)
		if new_level != status_effect_level:
			status_effect_level = new_level
		
	return add_named_status_effect(status_effect_name, status_effect_level)
	
## Get all StatusEffects with given name
func get_named_status_effects(status_effect_name:String) -> Array[StatusEffect]:
	var effects:Array[StatusEffect] = []
	for status_effect:StatusEffect in status_effects:
		if status_effect.status_effect_name == status_effect_name:
			effects.append(status_effect)
	return effects
	
## Get first StatusEffect with given name
func get_named_status_effect(status_effect_name:String) -> StatusEffect:
	for status_effect:StatusEffect in status_effects:
		if status_effect.status_effect_name == status_effect_name:
			return status_effect
	return null
	
	
## Get the combined level of all StatusEffects with a given name
func get_named_status_effect_level(status_effect_name:String) -> int:
	var lvl:int = 0
	for status_effect:StatusEffect in get_named_status_effects(status_effect_name):
		lvl += status_effect.level
	return lvl
	
## Remove the first StatusEffect with the given name from the effects list
## returns whether StatusEffect existed and removal was successful
func remove_named_status_effect(status_effect_name:String) -> bool:
	var status_effect:StatusEffect = get_named_status_effect(status_effect_name)
	if not status_effect:
		return false
	return remove_status_effect(status_effect)
	
## Remove ALL StatusEffects with the given name from the effects list
func remove_named_status_effects(status_effect_name:String) -> bool:
	var removed_any:bool = false
	while true:
		var status_effect:StatusEffect = get_named_status_effect(status_effect_name)
		if not status_effect:
			break
		else:
			removed_any = true
	return removed_any

func reset():
	health = max_health
	status_effects.clear()
	clear_turn_phases()

signal turn_started(combatant:Combatant)
signal turn_ended(combatant:Combatant)

## Emitted when any info changes about the Combatant changes, used by CombatantView
signal info_updated()

static func create_from_name(combatant_name:String) -> Combatant:
	var combatant_path:String = "%s%s.tscn" % [COMBATANT_BASE_PATH, combatant_name]
	if not ResourceLoader.exists(combatant_path):
		Err.err("No Combatant found with scene path %s" % combatant_path, 0)
		
	var combatant_scene:PackedScene = load(combatant_path)
	
	var combatant:Combatant = combatant_scene.instantiate()
	return combatant
