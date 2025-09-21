extends CardListView

class_name DPadCardListView

## Offset from list_node each card appears at
@export var card_offset:Vector2 = Vector2(34.0, 16.0)

## If set, Action name used to highlight top
@export var highlight_up_action:String = "up"
## If set, Action name used to highlight bottom
@export var highlight_down_action:String = "down"
## If set, Action name used to highlight left
@export var highlight_left_action:String = "left"
## If set, Action name used to highlight right
@export var highlight_right_action:String = "right"

const DIRS:Array[Vector2] = [
		Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT
	]
## Used for if less that 4 cards drawn
@onready var current_dirs:Array[Vector2] = DIRS.duplicate():set=_set_current_dirs
func _set_current_dirs(val:Array[Vector2]):
	current_dirs = val
	if card_list.size() > current_dirs.size():
		Err.err("card_list for DPadCardListView bigger than current_dirs (%d > %d)" % [card_list.size(), current_dirs.size()])
	update_list_node()
		
## Update card positioning in list
func update_list_node():
	# Ignore first_draw_index
	var i:int = 0
	for view:CardView in card_view_list:
		# Center card
		var card_pos:Vector2 = -(view.size*0.5)
		card_pos += current_dirs[i]*card_offset
		i += 1
		
		view.position = card_pos
				
func get_shown_card_count(first_i:int, full:bool=false) -> int:
	# Ignore first_draw_index
	return 4
	
	
func _input(ev: InputEvent) -> void:
	if is_visible_in_tree() and allow_selection and not card_view_list.is_empty():
		var new_highlighted_index:int = -1
		if highlight_up_action and ev.is_action_pressed(highlight_up_action):
			new_highlighted_index = current_dirs.find(Vector2.UP)
		elif highlight_down_action and ev.is_action_pressed(highlight_down_action):
			new_highlighted_index = current_dirs.find(Vector2.DOWN)
		elif highlight_left_action and ev.is_action_pressed(highlight_left_action):
			new_highlighted_index = current_dirs.find(Vector2.LEFT)
		elif highlight_right_action and ev.is_action_pressed(highlight_right_action):
			new_highlighted_index = current_dirs.find(Vector2.RIGHT)
			
		elif select_action and ev.is_action_pressed(select_action):
			if highlighted_card:
				Sound.play("button_select")
				card_selected.emit(highlighted_card)
				
		if new_highlighted_index != -1:
			highlighted_index = new_highlighted_index
	
func _draw() -> void:
	super()
	if draw_allow_selection:
		if allow_selection:
			var p:Vector2 = list_node.get_rect().get_center()
			draw_circle(p, 8.0, g.get_palette_colour(G.PaletteColour.DARK_PURPLE) , false, 2.0)
