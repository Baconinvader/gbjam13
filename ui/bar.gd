extends Control

class_name Bar

## If set, sets obj via node from g.
@export var global_node:String = "":set=_set_global_node
func _set_global_node(val:String):
	global_node = val
	if global_node:
		var new_obj:Node = g.get(global_node)
		if not new_obj:
			Err.warn("Bar attempted to get Obj via global_node: %s, but failed" % global_node)
		else:
			obj = new_obj

@export var obj:Node
@export var prop_name:String = ""

@export var max_prop_name:String = ""
## Can be used instead of max_prop_name
@export var max_val_override:int = 0

## If not set, bar itself will be hidden
@export var show_bar:bool = true
@export var val_per_block:float = 1.0:
	set(val):
		val_per_block = val
		update_bar()
		
## If non-zero, number of decimal places to show in val/max val
@export var decimals_to_show:int = 0

## Size of each block
@export var block_size:Vector2 = Vector2(4.0,8.0)
## Position to start drawing blocks from
@export var block_start_offset:Vector2 = Vector2.ZERO:
	set(val):
		block_start_offset = val
		update_bar()
		
## Gap between each block
@export var block_sep:float = 1.0:
	set(val):
		block_sep = val
		update_bar()
		
@export var show_empty_blocks:bool = true

@export var block_palette_colour:G.PaletteColour = G.PaletteColour.ORANGE
@export var block_outline_palette_colour:G.PaletteColour = G.PaletteColour.DARK_PURPLE

@export var block_empty_tex:Texture2D = preload("res://res/gfx/ui/bar_empty.tres")
@export var block_full_tex:Texture2D = preload("res://res/gfx/ui/bar_full.tres")


var block_colour:Color:
	get:return g.get_palette_colour(block_palette_colour)
var block_outline_colour:Color:
	get:return g.get_palette_colour(block_outline_palette_colour)

@export var text:String="":set=_set_text
func _set_text(val:String):
	text = val
	%text.text = text

var last_val:float = -1.0
var last_max_val:float = -1.0

## If set, display last val
@export var show_val:bool = false
## If set, display last max val
@export var show_max_val:bool = false
## Where to display val/max_val text
@export var val_text_offset:Vector2 = Vector2(0,8.0):
	set(val):
		val_text_offset = val
		update_bar(true)

## Ticks between updates
@export var max_update_ticks:int = 1
var update_ticks:int = 0

func _ready():
	if not obj:
		if global_node:
			update_global_node.call_deferred()
	else:
		update_bar(true)
		
func update_global_node():
	global_node = global_node
	if obj:
		update_bar(true)

func _physics_process(_delta: float) -> void:
	if update_ticks:
		update_ticks -= 1
	else:
		update_ticks = max_update_ticks
		update_bar()

## Called every max_update_ticks+1
func update_bar(force:bool=false):
	if not obj or (not visible and not force):
		return
		
	var val:float = obj.get(prop_name)
	var max_val:float = obj.get(max_prop_name) if max_prop_name else max_val_override
	if val != last_val or max_val != last_max_val or force:
		last_val = val
		last_max_val = max_val
		queue_redraw()
		
		if (show_val or show_max_val):

			%val_text.visible = true
			%val_text.position = val_text_offset
			var val_text:String
			if show_val:
				if show_max_val:
					val_text = "%%.%df/%%0.%df" % [decimals_to_show, decimals_to_show]
					val_text = val_text % [last_val, last_max_val]
				else:
					val_text = "%%.%df" % decimals_to_show
					val_text = val_text % last_val
			else:
				val_text = "%d" % last_max_val
			%val_text.text = val_text
		else:
			%val_text.visible = false
		
		
func _draw() -> void:
	if not show_bar:
		return
		
	var rect:Rect2 = Rect2(block_start_offset,block_size)
	var shown_val:float = 0.0
	while true:
		if show_empty_blocks:
			if shown_val + val_per_block > last_max_val:
				break
		else:
			if shown_val + val_per_block > last_val:
				break
				
		if shown_val <= last_val:
			if block_full_tex:
				draw_texture(block_full_tex, rect.position)
			else:
				draw_rect(rect, block_colour)
				
			if block_empty_tex:
				draw_texture(block_empty_tex, rect.position)
			else:
				draw_rect(rect, block_outline_colour, false, 1)
				
		elif show_empty_blocks:
			if block_empty_tex:
				draw_texture(block_empty_tex, rect.position)
			else:
				draw_rect(rect, block_outline_colour, false, 1)
			
		rect.position.x += block_size.x+block_sep
		
		shown_val += val_per_block
	


func _on_visibility_changed() -> void:
	update_bar(true)
