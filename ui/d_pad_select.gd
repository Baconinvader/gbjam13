extends Control

class_name DPadSelect

## If set, stopping all D-pad input, or the set input action, selects the highlighted dir
@export var select_on_release:bool = false

## If not set, stopping all D-pad input selects the highlighted dir
@export var select_input_names:Array[String] = ["a"]

@export var cursor_tex:Texture2D=load("res://ui/ui/cursor.tres"):get=_get_cursor_tex,set=_set_cursor_tex
func _get_cursor_tex() -> Texture2D:
	return %cursor.texture
func _set_cursor_tex(val:Texture2D):
	%cursor.texture = val
	if val:
		%cursor.visible = true
	else:
		%cursor.visible = false
		
## If set and dir_node exists, cursor pos set to dir_node pos
@export var move_cursor_to_dir_node:bool = true
		
## If move_cursor_to_dir_node not set, distance to move cursor to indicate direction
@export var cursor_dist:float = 16.0

var highlighted_dir:Vector2i = Vector2i.ZERO:set=_set_highlighted_dir
func _set_highlighted_dir(val:Vector2i):
	var old_dir = highlighted_dir
	if old_dir != val:
		highlighted_dir = val
		Sound.play("highlight")
		
		if highlighted_first_set:
			if not select_input_names and select_on_release:
				if val == Vector2i.ZERO:
					do_select()
		highlighted_first_set = true
		highlighted_changed.emit(old_dir)
signal highlighted_changed(old_val:Vector2i)
var highlighted_node:Node:get=_get_highlighted_node
func _get_highlighted_node() -> Node:
	return get_dir_node(highlighted_dir)

## Set when highlighted_dir first set
var highlighted_first_set:bool = false

var selected_dir:Vector2i = Vector2i.ZERO
signal selected()
var selected_node:Node:get=_get_selected_node
func _get_selected_node() -> Node:
	return get_dir_node(selected_dir)

@export var enabled_directions:Dictionary[Vector2i,bool] = {
	Vector2i.ZERO:true,
	Vector2i.UP:true,
	Vector2i.DOWN:true,
	Vector2i.LEFT:true,
	Vector2i.RIGHT:true,
	
	Vector2i(-1,-1):true,
	Vector2i(1,-1):true,
	Vector2i(-1,1):true,
	Vector2i(1,1):true
}
func can_highlight_dir(dir:Vector2i) -> bool:
	if not enabled_directions.get(dir, false):
		return false
	if not get_dir_node(dir):
		return false
	return true
		

## Path to Node (if any), related to a specific direction
@export var dir_node_paths:Dictionary[Vector2i,NodePath] = {
	Vector2i.ZERO:"",
	Vector2i.UP:"",
	Vector2i.DOWN:"",
	Vector2i.LEFT:"",
	Vector2i.RIGHT:"",
	
	Vector2i(-1,-1):"",
	Vector2i(1,-1):"",
	Vector2i(-1,1):"",
	Vector2i(1,1):""
}

func get_dir_node(dir:Vector2i):
	var np:NodePath = dir_node_paths.get(dir)
	if not np:
		return null
	return get_node_or_null(np)

func _input(ev: InputEvent) -> void:
	var k_ev := ev as InputEventKey
	if k_ev:
		
		if ev.is_action_pressed("up") or ev.is_action_pressed("down") or ev.is_action_pressed("left") or ev.is_action_pressed("right") or \
			ev.is_action_released("up") or ev.is_action_released("down") or ev.is_action_released("left") or ev.is_action_released("right"):
				update_highlighted_dir()
		
		for inp_name:String in select_input_names:
			if (select_on_release and ev.is_action_released(inp_name)) or (not select_on_release and ev.is_action_pressed(inp_name)):
				do_select()
				break

func _ready() -> void:
	update_cursor()

func update_highlighted_dir():
	var new_dir:Vector2i = Vector2i.ZERO
	if Input.is_action_pressed("up") or Input.is_action_just_released("up"):
		new_dir.y -= 1
	elif Input.is_action_pressed("down") or Input.is_action_just_released("down"):
		new_dir.y += 1
	elif Input.is_action_pressed("left") or Input.is_action_just_released("left"):
		new_dir.x -= 1
	elif Input.is_action_pressed("right") or Input.is_action_just_released("right"):
		new_dir.x += 1
		
	if can_highlight_dir(new_dir):
		highlighted_dir = new_dir
	update_cursor()
		
## Actually select a direction, override as required
## Or use signal I guess
func do_select():
	selected_dir = highlighted_dir
	Sound.play("button_select")
	selected.emit()
	
## Set cursor position based on highlight
func update_cursor():
	if not %cursor.texture:
		return
		
	if not highlighted_first_set and highlighted_dir == Vector2i.ZERO:
		%cursor.visible = false
		return
		
	%cursor.visible = true
	
	if move_cursor_to_dir_node and highlighted_node:
		%cursor.global_position = highlighted_node.global_position
	else:
		%cursor.position = highlighted_dir*cursor_dist
		
	
	
