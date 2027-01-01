extends EntityActor

class_name Combatant

const COMBATANT_BASE_PATH:String = "res://battle/combatant/"
@export var combatant_icon_base_path:String = "res://res/gfx/ent/enemy/battle_icons/"
@export var combatant_small_icon_base_path:String = "res://res/gfx/ent/enemy/"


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

## Base damage type used in calculate_damage_to, if not overriden
@export var base_damage_type:g.DamageType = g.DamageType.SHARP

## Added to damage
@export_range(0,10,1.0) var base_damage:float = 1.0
var damage:float:get=_get_damage
func _get_damage() -> float:
	var dmg:float = base_damage
	for eff:StatusEffect in status_effects: dmg = eff.modify_damage(dmg)
	return maxf(0.0,dmg)
	
## Subtracted from damage
var defence:float:get=_get_base_defence
func _get_base_defence() -> float:
	var def:float = base_defence
	for eff:StatusEffect in status_effects: def = eff.modify_defence(def)
	return def # You CAN have neg defence
	
@export_range(0,1,0.05) var base_accuracy:float = 1.0
## Chance of an attack being successful
var accuracy:float:get=_get_accuracy
func _get_accuracy() -> float:
	var acc:float = base_accuracy
	for eff:StatusEffect in status_effects: acc = eff.modify_accuracy(acc)
	return clamp(acc,0.0,1.0)
	
@export var side:String = "Enemy"
	
## Current battle Combatant is in, if any
var battle_handler:BattleHandler:
	set(val):
		if battle_handler:
			battle_handler.started.disconnect(_on_battle_handler_started)
			battle_handler.ended.disconnect(_on_battle_handler_ended)
		battle_handler = val
		if battle_handler:
			battle_handler.started.connect(_on_battle_handler_started)
			battle_handler.ended.connect(_on_battle_handler_ended)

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


func _on_battle_handler_started():
	pass

func _on_battle_handler_ended(_winner:String):
	pass

## Do some damage to this Actor
func take_damage(amount:float, effect_name:String=""):
	health = maxf(health-amount, 0.0)
	damage_taken.emit(amount, effect_name)
	if is_equal_approx(health, 0.0):
		die_queued = true
		if g.stage_manager.current_stage:
			g.stage_manager.current_stage.mcs("die", {"target":self})
	
signal damage_taken(amount:float, effect_name:String)
	
## Recover some health
func heal(amount:float, effect_name:String):
	health = minf(health+amount, max_health)
	healed.emit(amount, effect_name)

signal healed(amount:float, effect_name:String)

## Get the amount of damage RESISTED from an attack,
## override as required, make sure to call in calculate_damage_to
func calculate_defence_from_damage(amount:float, _type:g.DamageType, _source:Object=null) -> float:
	return minf(base_defence, amount)

## Get the amount of damage this Combatant should apply to a target,
## override as required
func calculate_damage_to(target:Actor) -> float:
	var dmg:float = base_damage
	var dmg_mod = target.calculate_defence_from_damage(dmg, base_damage_type, self)
	
	return dmg - dmg_mod
	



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
	
func reset():
	health = max_health

func _on_battle_started():
	pass

#TODO make work with BV stage
signal turn_started(combatant:Combatant)
signal turn_ended(combatant:Combatant)

## Emitted when any info changes about the Combatant changes, used by CombatantActorView
signal info_updated()

static func create_from_name(combatant_name:String) -> Combatant:
	var combatant_path:String = "%s%s.tscn" % [COMBATANT_BASE_PATH, combatant_name]
	if not ResourceLoader.exists(combatant_path):
		Err.err("No Combatant found with scene path %s" % combatant_path, 0)
		
	var combatant_scene:PackedScene = load(combatant_path)
	
	var combatant:Combatant = combatant_scene.instantiate()
	return combatant
