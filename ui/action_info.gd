@tool
extends Control

class_name ActionInfo

const ACT_ICON_BASE_PATH:String = "res://res/gfx/ui/actions/"
const ACT_ICON_MARGIN:Vector2 = Vector2(4.0, 4.0)

@onready var icon_node:TextureRect = $icon
@onready var act_label_node:Label = $icon/action
@onready var info_node:Label = $info

## Offset of info text box from base
@export var info_offset:Vector2 = Vector2(0,-24):set=_set_info_offset
func _set_info_offset(val:Vector2):
	info_offset = val
	if Engine.is_editor_hint() or is_node_ready(): update_info()

## Resources for the different action icons
static var act_icon_dict:Dictionary = {}

static func _static_init() -> void:
	for file_name:String in ResourceLoader.list_directory(ACT_ICON_BASE_PATH):
		if file_name.begins_with("action_icon_"):
			# Un-needed now because ResourceLoader.list_directory exists
			#file_name = file_name.replace(".import","")
			#file_name = file_name.replace(".remap","")
			var act_name:String = file_name.trim_prefix("action_icon_").trim_suffix("."+file_name.get_extension())
			act_icon_dict[act_name] = ResourceLoader.load(ACT_ICON_BASE_PATH+file_name)

## If not set, text will not be shown, only the action icon
@export var show_info:bool = true:set=_set_show_info
func _set_show_info(val:bool):
	show_info = val
	update_info()

## Action to show the action for
@export var action_string:String="a":set=_set_action_string
func _set_action_string(val:String):
	action_string = val
	update_action_info()

@export var text:String:set=_set_text
func _set_text(val:String):
	text = val
	update_info()
	
func update_info():
	if not Engine.is_editor_hint() and not is_node_ready():
		return
		
	setup_editor_nodes()
	
	
	
	var full_text:String = text
	#if not enabled:
	#	full_text = "[s]%s[/s]" % full_text
	if full_text.length() > 14:
		info_node.add_theme_font_size_override("font_size",9)
	if full_text.length() > 12:
		info_node.add_theme_font_size_override("font_size",11)
	elif full_text.length() > 10:
		info_node.add_theme_font_size_override("font_size",14)
	elif full_text.length() > 8:
		info_node.add_theme_font_size_override("font_size",15)
	else:
		info_node.add_theme_font_size_override("font_size",16)
		
	info_node.text = full_text
	
	
	if show_info:
		info_node.visible = true
	else:
		info_node.visible = false
		
	var text_colour:Color = Color.WHITE
	if not enabled:
		text_colour = Color.RED
		
	icon_node.self_modulate = text_colour
		
	#$icon.self_modulate = text_colour
	if act_label_node:
		act_label_node.add_theme_color_override("font_color",text_colour)
		icon_node.add_theme_color_override("font_color",text_colour)
		info_node.add_theme_color_override("font_color",text_colour)
	
	var icon_size:Vector2 = icon_node.texture.get_size()
	#custom_minimum_size.y = icon_size.y
	info_node.position.x = icon_size.x + 4
	
	info_node.position.x += info_offset.x
	info_node.position.y = info_offset.y
	
	#if show_info:
	#	var info_rect:Rect2 = info_node.get_rect()
	#	custom_minimum_size.x = info_rect.end.x
	#	custom_minimum_size.y = maxi(info_rect.end.y, icon_size.y)
	#else:
	#	custom_minimum_size.x = icon_size.x
	#	custom_minimum_size.y = icon_size.y
	
		
func update_action_info():
	if not Engine.is_editor_hint() and not is_node_ready():
		return
	setup_editor_nodes()
		
	var disp_act_string = action_string
	if disp_act_string.length() > 6:
		act_label_node.add_theme_font_size_override("font_size",8)
	elif disp_act_string.length() > 3:
		act_label_node.add_theme_font_size_override("font_size",12)
	else:
		act_label_node.add_theme_font_size_override("font_size",20)
		
	act_label_node.text = disp_act_string.capitalize()
	act_label_node.add_theme_color_override("font_color", Color.BLACK)
	act_label_node.add_theme_font_size_override("font_size", 18)
	
	# Set icon based on action
	var act_icon:Texture2D = act_icon_dict.get(disp_act_string.to_lower(), null)
	if not act_icon:
		# Default icon + key label
		act_icon = preload("res://res/gfx/ui/actions/action_icon_empty.tres")
		act_label_node.visible = true
	else:
		act_label_node.visible = false

	icon_node.texture = act_icon
	
	
	# $icon.get_rect().position.x +
	act_label_node.size = act_icon.get_size() - (ACT_ICON_MARGIN*2)
	act_label_node.position = ACT_ICON_MARGIN
	
	update_info()

@export var enabled:bool=true:set=_set_enabled
func _set_enabled(val:bool):
	enabled = val
	update_info()
	
	
## Used to setup node paths while in editor since @onready doesn't work
func setup_editor_nodes():
	if Engine.is_editor_hint():
		icon_node = $icon
		act_label_node = $icon/action
		info_node = $info
	
func _ready() -> void:	
	enabled = enabled
	action_string = action_string
	
