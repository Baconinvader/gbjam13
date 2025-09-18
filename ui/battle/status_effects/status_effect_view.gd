extends Control

class_name StatusEffectView

## If set, view will only show info for a single StatusEffect
@export var single_status_effect:StatusEffect:set=_set_single_status_effect
func _set_single_status_effect(val:StatusEffect):
	if single_status_effect:
		single_status_effect.level_changed.disconnect(_on_single_status_effect_level_changed)
	single_status_effect = val
	if single_status_effect:
		single_status_effect.level_changed.connect(_on_single_status_effect_level_changed)
	update_info()

## If set, view will show combined status effect info for all effects of a name
## in the list
@export var status_effect_name:String = ""
## Whether or not the view is showing info for multiple StatusEffect objects
var combine:bool:get=_get_combine
func _get_combine() -> bool:
	if status_effect_name:
		return true
	else:
		return false

## If combine, Entity searched for StatusEffects
## Otherwise, Entity if single_status_effect
var entity:Entity:get=_get_entity,set=_set_entity
var _entity:Entity = null
func _get_entity() -> Entity:
	if not combine:
		return single_status_effect.entity
	else:
		return _entity
func _set_entity(val:Entity):
	if not combine:
		Err.err("Cannot set entity for StatusEffectView with single_status_effect")
	else:
		if _entity:
			_entity.status_effects_changed.disconnect(_on_entity_status_effects_changed)
			_entity.status_effect_turns_changed.disconnect(_on_entity_status_effect_turns_changed)
		_entity = val
		if _entity:
			_entity.status_effects_changed.connect(_on_entity_status_effects_changed)
			_entity.status_effect_turns_changed.connect(_on_entity_status_effect_turns_changed)
		update_info()
	
## If combine, all the effects in the status effect list being viewed
## Otherwise, just the single_status_effect
var status_effects:Array[StatusEffect]:get=_get_status_effects
func _get_status_effects() -> Array[StatusEffect]:
	if not combine:
		if not single_status_effect:
			return []
		return [single_status_effect]

	else:
		if not entity:
			return []
		return entity.get_named_status_effects(status_effect_name)

## First effect in status_effects
## If not combine, same as single_status_effect
var first_status_effect:StatusEffect:get=_get_first_status_effect
func _get_first_status_effect() -> StatusEffect:
	if status_effects.is_empty():
		return null
	return status_effects[0]
	
## If combine, combined level of StatusEffects
## Otherwise, level of single_status_effect
var status_effect_level:int:get=_get_status_effect_level
func _get_status_effect_level() -> int:
	var lvl:int = 0
	if combine:
		for status_effect:StatusEffect in status_effects:
			lvl += status_effect.level
	else:
		lvl = single_status_effect.level
	return lvl

func _on_single_status_effect_level_changed(_effect:StatusEffect, _old_level:int):
	update_info()
	
func _on_entity_status_effects_changed(_added_effect:StatusEffect, _removed_effect:StatusEffect):
	update_info()
	
func _on_entity_status_effect_turns_changed(_old_turns:int):
	update_info()

func update_info():
	if not first_status_effect:
		%level.visible = false
		%icon.visible = false
		
		%turns_left.visible = false
	else:
		%level.text = "lvl %s" % status_effect_level
		%icon.texture = first_status_effect.icon_tex
		
		%level.visible = true
		%icon.visible = true
		
		if first_status_effect.temp:
			%turns_left.text = "%s" % first_status_effect.turns
			%turns_left.visible = true
		else:
			%turns_left.visible = false
		
		
