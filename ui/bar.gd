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

@export var val_per_block:float = 1.0

## Size of each block
@export var block_size:Vector2 = Vector2(4.0,8.0)
## Position to start drawing blocks from
@export var block_start_offset:Vector2 = Vector2.ZERO
## Gap between each block
@export var block_sep:float = 1.0
@export var show_empty_blocks:bool = true

@export var block_colour:Color = Color.GREEN
@export var block_outline_colour:Color = Color.BLACK

@export var text:String="":set=_set_text
func _set_text(val:String):
	text = val
	%text.text = text

var last_val:float = -1.0
var last_max_val:float = -1.0

## Ticks between updates
@export var max_update_ticks:int = 1
var update_ticks:int = 0

func _physics_process(_delta: float) -> void:
	if update_ticks:
		update_ticks -= 1
	else:
		update_ticks = max_update_ticks
		update_bar()

## Called every max_update_ticks+1
func update_bar():
	if not obj:
		return
		
	var val:float = obj.get(prop_name)
	var max_val:float = obj.get(max_prop_name)
	if val != last_val or max_val != last_max_val:
		last_val = val
		last_max_val = max_val
		queue_redraw()
		
		
func _draw() -> void:
	var rect:Rect2 = Rect2(block_start_offset,block_size)
	var shown_val:float = 0.0
	while true:
		if show_empty_blocks:
			if shown_val + val_per_block > last_max_val:
				break
		else:
			if shown_val + val_per_block > last_val:
				break
				
		if shown_val + val_per_block <= last_val:
			draw_rect(rect, block_colour)
			draw_rect(rect, block_outline_colour, false, 1)
		elif show_empty_blocks:
			draw_rect(rect, block_outline_colour, false, 1)
			
		rect.position.x += block_size.x+block_sep
		
		shown_val += val_per_block
	
