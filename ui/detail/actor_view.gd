extends Control

class_name ActorView

var actor:Actor:set=_set_actor
func _set_actor(val:Actor):
	if actor == val: return
	
	if actor:
		actor.tex_changed.disconnect(_on_actor_tex_changed)

	actor = val
	if actor:
		actor.tex_changed.connect(_on_actor_tex_changed)

		
	update_info()
	
func _on_actor_damage_taken(amount:float, effect_name:String):
	if effect_name:
		var new_effect:Effect = Effect.make_effect(effect_name, size*0.5, self, Vector2.ZERO, -1.0)
		new_effect.scale = size / new_effect.frames_size
		
func _on_actor_healed(amount:float, effect_name:String):
	if effect_name:
		var new_effect:Effect = Effect.make_effect(effect_name, size*0.5, self, Vector2.ZERO, -1.0)
		new_effect.scale = size / new_effect.size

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
	
## Whether this ActorView should be marked as "small" or not. Used for e.g textures
@export var is_small:bool = false

func _on_actor_tex_changed(old_val:Texture2D):
	update_info()

func _ready() -> void:
	update_info()

func update_info():
	if not actor:
		%tex.texture = null
		%actor_name.text = "[NOENT]"
		return
		
	%tex.texture = actor.tex
	
		
	if is_small and actor.small_tex:
		$tex.texture = actor.small_tex
	
	if "pretty_name" in actor:
		%actor_name.text = actor.pretty_name
	else:
		%actor_name.text = actor.actor_name + ("_%d" % actor.actor_id)
		
	if show_footer and has_footer:
		%footer.visible = true
	else:
		%footer.visible = false
	
