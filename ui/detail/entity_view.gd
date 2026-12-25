extends Control

class_name EntityView

var entity:Entity:set=_set_entity
func _set_entity(val:Entity):
	if entity == val: return
	
	if entity:
		entity.tex_changed.disconnect(_on_entity_tex_changed)
		entity.damage_taken.disconnect(_on_entity_damage_taken)
		entity.healed.disconnect(_on_entity_damage_taken)
		
	entity = val
	if entity:
		entity.tex_changed.connect(_on_entity_tex_changed)
		entity.damage_taken.connect(_on_entity_damage_taken)
		entity.healed.connect(_on_entity_damage_taken)
		
	update_info()

## Use to show/hide footer with details
@export var show_footer:bool = false:set=_set_show_footer
func _set_show_footer(val:bool):
	var old_val:bool = show_footer
	show_footer = val
	if is_node_ready() and is_node_ready() and old_val != val:  update_info()
		
## If not set, never show footer
@export var has_footer:bool = false:set=_set_has_footer
func _set_has_footer(val:bool):
	var old_val:bool = show_footer
	has_footer = val
	if is_node_ready() and old_val != val:  update_info()
	
## Whether this EntityView should be marked as "small" or not. Used for e.g textures
@export var is_small:bool = false

func _on_entity_tex_changed(old_val:Texture2D):
	update_info()

func _ready() -> void:
	update_info()

func update_info():
	if not entity:
		%tex.texture = null
		%entity_name.text = "[NOENT]"
		return
		
	if entity.tex and entity.tex.resource_path == "res://res/gfx/ent/detail_entity.png":
		Err.warn("EntityView %s detected Entity %s with default tex" % [self, entity])
		%tex.texture = null
	else:
		%tex.texture = entity.tex
	
		
	if is_small and entity.small_tex:
		$tex.texture = entity.small_tex
	
	if "pretty_name" in entity:
		%entity_name.text = entity.pretty_name
	else:
		%entity_name.text = entity.entity_name + ("_%d" % entity.entity_id)
		
	if show_footer and has_footer:
		%footer.visible = true
	else:
		%footer.visible = false
	
func _on_entity_damage_taken(amount:float, effect_name:String):
	if effect_name:
		var new_effect:Effect = Effect.make_effect(effect_name, size*0.5, self, Vector2.ZERO, -1.0)
		new_effect.scale = size / new_effect.frames_size
		
func _on_entity_healed(amount:float, effect_name:String):
	if effect_name:
		var new_effect:Effect = Effect.make_effect(effect_name, size*0.5, self, Vector2.ZERO, -1.0)
		new_effect.scale = size / new_effect.size
