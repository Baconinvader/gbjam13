extends Node

class_name StatusEffect

const STATUS_EFFECTS_BASE_PATH:String = "res://battle/status/"

## Name of StatusEffect, keep empty to return name of class
@export var status_effect_name:String = "":get=_get_status_effect_name
func _get_status_effect_name() -> String:
	if status_effect_name:
		return status_effect_name
		
	return _global_class_name
# Need to set this as onready, returns StatusEffect if done in getter?
@onready var _global_class_name:String = get_script().get_global_name()

## Pretty name of StatusEffect, used for StatusEffectView
## Defaults to status_effect_name.capitalize
@export var pretty_name:String = "":get=_get_pretty_name
func _get_pretty_name() -> String:
	if pretty_name:
		return pretty_name
	return status_effect_name.capitalize()
	
## Description of StatusEffect
@export_multiline var description:String

## Turns this effect will be applied for
## If set to -1, effect lasts until manually ended
@export var max_turns:int = 3

## Remaining turns
@onready var turns:int = max_turns:set=_set_turns
func _set_turns(val:int):
	var old_val:int = turns
	turns = val
	if old_val != val:
		turns_changed.emit(old_val)
	
	if turns == 0:
		end()
## Called whenever the number of turns this StatusEffect has left changes
signal turns_changed(old_turns:int)

## Whether or not this StatusEffect has a set number of turns
var temp:bool:get=_get_temp
func _get_temp() -> bool:
	if turns == -1:
		return false
	return true

## "Level" of the StatusEffect
## Do not use for stacking, instead have multiple effects and combine them in view
@export var level:int = 1:set=_set_level
func _set_level(val:int):
	var old_val = val
	if val != level:
		level = val
		if combatant:
			level_changed.emit(self, old_val)
## Maximum level of the StatusEffect
@export var max_level:int = 3
	

@export var icon_tex:Texture2D = preload("res://res/gfx/status_effects/default_icon.tres")

## Combatant this StatusEffect applies to
## Should be set by the Entity
var combatant:Combatant = null:set=_set_combatant
func _set_combatant(val:Combatant):
	if combatant:
		combatant.turn_started.disconnect(_on_combatant_turn_started)
		combatant.turn_ended.disconnect(_on_combatant_turn_ended)
	combatant = val
	if combatant:
		combatant.turn_started.connect(_on_combatant_turn_started)
		combatant.turn_ended.connect(_on_combatant_turn_ended)
	

## Emitted when start() called
signal started(status_effect:StatusEffect)
## Emitted when end() called
signal ended(status_effect:StatusEffect)
## Emitted when removed from Entity status effect list (basically in case the list is cleared)
signal removed(status_effect:StatusEffect)
## Called when level modified (probably from it being stackable)
signal level_changed(status_effect:StatusEffect, old_level:int)
	
## Begin the effect
## Prefer to hook up the started event instead of overriding
func start():

	started.emit(self)
	
## End the effect
## Prefer to hook up the ended event instead of overriding
func end():
	ended.emit(self)
	if combatant:
		combatant.remove_status_effect(self)
	
	
## Called every time the Combatant starts it's new turn
func update_turns():
	if temp:
		turns -= 1

## Change damage being done by Combatant if needed
func modify_damage(base:float) -> float:
	return base
	
## Change defence of Combatant
func modify_defence(base:float) -> float:
	return base
	
## Change hit chance of combatant
func modify_accuracy(base:float) -> float: 
	return base
	
func _on_combatant_turn_started(_combatant:Combatant):
	pass
	
func _on_combatant_turn_ended(_combatant:Combatant):
	pass
	
## Converts a StatusEffect class name to it's scene path
static func name_to_path(status_effect_name:String, suffix:String="") -> String:
	var path_name:String
	if status_effect_name.is_absolute_path():
		path_name = status_effect_name
	else:
		path_name = STATUS_EFFECTS_BASE_PATH
		path_name += status_effect_name.to_snake_case()+"%s.tscn" % suffix
	return path_name
	
## Create StatusEffect object from name and level
static func from_data(status_effect_name:String, level:int) -> StatusEffect:
	var scene_path:String = name_to_path(status_effect_name)
	if not ResourceLoader.exists(scene_path):
		scene_path = name_to_path(status_effect_name, "_status_effect")
		if not ResourceLoader.exists(scene_path):
			Err.err("Cannot find StatusEffect class with name \"%s\"" % status_effect_name)
			return null
		
	var status_effect_node:StatusEffect = load(scene_path).instantiate()
	status_effect_node.level = level
	var scr:Script = status_effect_node.get_script()
	var sname:String = scr.get_global_name()
	return status_effect_node
