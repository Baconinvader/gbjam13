@tool
extends Node2D

class_name WorldPrompt

## When fading/unfading/showing/hiding, speed to change alpha
#const ALPHA_CHANGE_SPEED:float = 0.5


var oscillate_tween:Tween

@onready var action_base_node:Node2D = $action_base
@onready var action_node:Sprite2D = $action_base/action
@onready var action_info_node:ActionInfo = $action_base/action/action_info

@onready var info_node:Node2D = $info
@onready var icon_node:Sprite2D = $info/icon
@onready var anim_icon_node:AnimatedSprite2D = $info/anim_icon
@onready var text_node:Label = $info/text

## Action to show the key info for
@export var action_string:String="":get=_get_action_string,set=_set_action_string
func _get_action_string() -> String:
	return action_string
func _set_action_string(val:String):
	action_string = val
	if (not Engine.is_editor_hint() and not is_node_ready()):
		return 
	
	setup_editor_nodes()
	
## Icon to display (underneath the info)
@export var icon_tex:Texture2D:set=_set_icon_tex
func _set_icon_tex(val:Texture2D):
	icon_tex = val
	update_info()
	
## SpriteFrames to display
@export var icon_frames:SpriteFrames:set=_set_icon_frames
func _set_icon_frames(val:SpriteFrames):
	icon_frames = val
	update_info()
	
## Text to display, if any
@export_multiline var text:String:set=_set_text
func _set_text(val:String):
	text = val
	update_info()
	
## Offset of displayed key relative to icon
@export var action_base_offset:Vector2:set=_set_action_base_offset
func _set_action_base_offset(val:Vector2):
	action_base_offset = val
	update_info()
	
## Maximum distance from player at which this KeyPrompt is shown unfaded
## Beyond this, it will be hidden or transparent
## If set to < 0, will always be solid
@export var solid_distance:float = 48.0:set=_set_solid_distance
func _set_solid_distance(val:float):
	solid_distance = val
	update_info()
	
	
## Maximum distance from player at which this KeyPrompt is shown faded
## Beyond this, it will be hidden
## If set to < 0, will never be hidden
@export var transparent_distance:float = 128.0:set=_set_transparent_distance
func _set_transparent_distance(val:float):
	transparent_distance = val
	update_info()
	
## Cache value of whether solid_distance < 0.0 and transparent_distance < 0.0
var c_is_always_visible:bool
	
@export var icon_scale:float=1.0:set=_set_icon_scale
func _set_icon_scale(val:float):
	icon_scale = val
	update_info()
	
@export var icon_offset:Vector2=Vector2.ZERO:set=_set_icon_offset
func _set_icon_offset(val:Vector2):
	icon_offset = val
	update_info()
	
@export var text_scale:float=1.0:set=_set_text_scale
func _set_text_scale(val:float):
	text_scale = val
	update_info()
	
@export var text_offset:Vector2=Vector2.ZERO:set=_set_text_offset
func _set_text_offset(val:Vector2):
	text_offset = val
	update_info()
	
@export var action_icon_scale:float=1.0:set=_set_action_icon_scale
func _set_action_icon_scale(val:float):
	action_icon_scale = val
	update_info()

## When being displayed as faded, the alpha to display at
@export var transparent_alpha:float = 0.5

## If set, KeyPrompt will be deleted after first being made solid the next time
## player goes beyond transparent_distance
@export var delete_on_hidden:bool = true

@export var oscillate_dist:float = 6.0
@export var oscillate_time:float = 4.0

## Cache value of whether oscillation occurs
var c_do_oscillate:bool

## Set when player first enters solid_sitance
var has_been_shown_solid:bool = false

## Called during _ready or when first made visible
## Used to prevent mass-setup of e.g. interact arrows when not needed
var has_been_setup:bool = false
	
func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
		
	# TODO optimise
	if not c_is_always_visible:
		# Set target alpha
		var player_distance:float = g.player.global_position.distance_to(global_position)
		var target_alpha:float
		if transparent_distance > 0.0 and player_distance > transparent_distance:
			target_alpha = 0.0
		elif solid_distance > 0.0 and player_distance > solid_distance:
			target_alpha = transparent_alpha
		else:
			target_alpha = 1.0
			has_been_shown_solid = true
			
		# Shift towards target alpha
		#var change:float = ALPHA_CHANGE_SPEED*delta
		#if not is_zero_approx(target_alpha - modulate.a):
		#	if target_alpha - modulate.a > 0.0:
		#		modulate.a = minf(modulate.a+change, target_alpha)
		#	else:
		#		modulate.a = maxf(modulate.a-change, target_alpha)
				
		#	if delete_on_hidden and has_been_shown_solid and is_equal_approx(modulate.a, 0.0):
		#		queue_free()
	
func update_info():
	if not Engine.is_editor_hint() and not is_node_ready():
		return
		
	if solid_distance < 0.0 and transparent_distance < 0.0:
		c_is_always_visible = true
	else:
		c_is_always_visible = false
		
	setup_editor_nodes()
	if not is_instance_valid(action_base_node):
		print("WorldPrompt setup error")
		return
	action_base_node.position = action_base_offset
	
	icon_node.offset = icon_offset
	icon_node.scale = Vector2(icon_scale, icon_scale)
	if icon_tex:
		icon_node.visible = true
		icon_node.texture = icon_tex
	else:
		icon_node.visible = false
		
	anim_icon_node.offset = icon_offset
	anim_icon_node.scale = Vector2(icon_scale, icon_scale)
	if icon_frames:
		anim_icon_node.visible = true
		anim_icon_node.sprite_frames = icon_frames
		anim_icon_node.play()
	else:
		anim_icon_node.visible = false
	
	
	text_node.position = text_offset - (text_node.size*text_scale*0.5)
	text_node.scale = Vector2(text_scale, text_scale)
	if text:
		text_node.text = text
		text_node.visible = true
	else:
		text_node.visible = false
	
	action_node.scale = Vector2(action_icon_scale, action_icon_scale)
		
	var action_icon_size:Vector2 = action_info_node.icon_node.texture.get_size()*action_icon_scale
	
	var offset:Vector2 = Vector2.ZERO
	offset.x = -action_icon_size.x * 0.5


	action_node.position = offset
	
	if action_info_node.action_string:
		action_node.visible = true
	else:
		action_node.visible = false
	
		
## Used to setup node paths while in editor since @onready doesn't work
func setup_editor_nodes():
	if Engine.is_editor_hint():
		if not get_node_or_null("action_base"):
			print("WorldPrompt setup error")
			return
		action_base_node = $action_base
		action_node = $action_base/action
		action_info_node = $action_base/action/action_info
		info_node = $info
		icon_node = $info/icon
		anim_icon_node = $info/anim_icon
		text_node = $info/text
		
func _ready():
	if Engine.is_editor_hint():
		pass
	else:
		if visible:
			# If not visible, setup in _on_visibility_changed
			do_setup()
		
func do_setup():
	has_been_setup = true
	if not is_zero_approx(oscillate_dist) and not is_zero_approx(oscillate_time):
		c_do_oscillate = true
	else:
		c_do_oscillate = false
		
	if c_do_oscillate:
		oscillate_tween = create_tween()
		oscillate_tween.set_trans(Tween.TRANS_SINE)
		oscillate_tween.set_loops(-1)

		oscillate_tween.tween_property(action_node, "position:y", oscillate_dist, oscillate_time*0.5)
		oscillate_tween.tween_property(action_node, "position:y", -oscillate_dist, oscillate_time*0.5)

	action_string = action_string
	update_info()


func _on_visibility_changed() -> void:
	if not has_been_setup and is_node_ready():
		do_setup()
