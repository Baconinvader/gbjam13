@tool

extends NinePatchRect

class_name PatchPanel

## Prefer to set this instead of Texture because why not
@export var tex:Texture2D = preload("res://res/gfx/ui/ui_text_box.png"):set=_set_tex
func _set_tex(val:Texture2D):
	tex = val
	update_info()
	
@export var interior_tex:Texture2D = null:set=_set_interior_tex
func _set_interior_tex(val:Texture2D):
	interior_tex = val
	update_info()
	
@export var patch_margin:int = 3:set=_set_patch_margin
func _set_patch_margin(val:int):
	patch_margin = val
	update_info()

func _ready() -> void:
	update_info()
	
func update_info():
	# Please work I beg you
	set_anchors_preset.call_deferred(PRESET_FULL_RECT)
	
	texture = tex
	
	patch_margin_left = patch_margin
	patch_margin_right = patch_margin
	patch_margin_top = patch_margin
	patch_margin_bottom = patch_margin
	
	if get_node_or_null("interior"):
		if interior_tex:
			$interior.texture = interior_tex
			$interior.visible = true
		else:
			$interior.visible = false
