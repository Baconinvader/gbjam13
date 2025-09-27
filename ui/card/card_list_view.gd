extends Control

class_name CardListView

## Control to use for the card list
@export_node_path("Control") var list_node_path:NodePath = NodePath("list_node_ctl")
var list_node:Control:get=_get_list_node
func _get_list_node() -> Control:
	return get_node(list_node_path)
	
## Base PackedScene to use for CardViews
@export var card_view_scene:PackedScene = preload("res://ui/card/card_view.tscn")

@export var highlight_colour_index:G.PaletteColour = G.PaletteColour.PURPLE
@export var scroll_bar_colour_index:G.PaletteColour = G.PaletteColour.ORANGE
@export var scroll_cursor_colour_index:G.PaletteColour = G.PaletteColour.DARK_PURPLE

## Horizontal spacing for views with different card names
@export var card_diff_sep:float = 40.0
## Horizontal spacing for views with same card names
@export var card_same_sep:float = 12.0
## Offset to display highlighted Card at, if any
@export var card_highlight_offset:Vector2 = Vector2(0.0, -4.0)

## If set, can highlight/select cards
@export var allow_selection:bool = true:set=_set_allow_selection
func _set_allow_selection(val:bool):
	var old_val:bool = allow_selection
	allow_selection = val
	allow_selection_set.emit(old_val)
	if allow_selection:
		highlighted_view = highlighted_view
	else:
		## Steal focus from highlighted_view
		if highlighted_view: grab_focus()
		
	if draw_allow_selection:
		queue_redraw()
## Emitted whenever allow_selection set
signal allow_selection_set(old_val:bool)
		
## If set, highlighted_view set automatically whenever possible if it is unset
@export var auto_highlight:bool=true:set=_set_auto_highlight
func _set_auto_highlight(val:bool):
	auto_highlight = val
	if auto_highlight:
		if card_view_list and not _highlighted_view: highlighted_view = card_view_list[0]
		
## Whether or not to provide a visual indicator that this CardListView allows selection
@export var draw_allow_selection:bool:set=_set_draw_allow_selection
func _set_draw_allow_selection(val:bool):
	draw_allow_selection = val
	queue_redraw()
	
## Whether or not to draw the scroll bar
@export var draw_scroll:bool:set=_set_draw_scroll
func _set_draw_scroll(val:bool):
	draw_scroll = val
	queue_redraw()
	
@export var draw_scroll_offset:Vector2:set=_set_draw_scroll_offset
func _set_draw_scroll_offset(val:Vector2):
	draw_scroll_offset = val
	queue_redraw()

## If set, Action name used to highlight next Card
@export var highlight_next_action:String = "right"
## If set, Action name used to highlight left Card
@export var highlight_prev_action:String = "left"

## If set, Action name used to select a Card
@export var select_action:String = "a"

var highlighted_view:CardView = null:get=_get_highlighted_view,set=_set_highlighted_view
var _highlighted_view:CardView = null
func _get_highlighted_view() -> CardView:
	return _highlighted_view
func _set_highlighted_view(val:CardView):
	_highlighted_view = val
	_highlighted_index = card_view_list.find(_highlighted_view)
	update_highlight_info()
		
var highlighted_index:int:get=_get_highlighted_index,set=_set_highlighted_index
var _highlighted_index:int = -1
func _get_highlighted_index() -> int:
	return _highlighted_index
func _set_highlighted_index(val:int):
	old_highlighted_index = _highlighted_index
	_highlighted_index = val
	_highlighted_view = card_view_list[_highlighted_index] if _highlighted_index != -1 else null
	update_highlight_info()
	
var old_highlighted_index = -1
func update_highlight_info():
	if old_highlighted_index != _highlighted_index:
		Sound.play("highlight_card", true)
	highlighted_card_set.emit(highlighted_card)
	if _highlighted_view:
		_highlighted_view.grab_focus()
		
		var shown_cards:int = get_shown_card_count(first_draw_index, true)
		
		var old_first_draw_index:int = first_draw_index
		# Ensure we always see the highlighted card
		if first_draw_index > _highlighted_index: # Left
			first_draw_index = _highlighted_index

		else: # Right
			last_draw_index = (first_draw_index + shown_cards) - 1
			if last_draw_index < _highlighted_index:
				first_draw_index = (_highlighted_index - shown_cards) + 1

		last_draw_index = (first_draw_index + shown_cards) - 1
		if draw_scroll:
			queue_redraw()

		#if first_draw_index > 0:
		#	%arrow_scroll_left.visible = true
		#else:
		#	%arrow_scroll_left.visible = false
		
		#var shown_cards:int = get_shown_card_count(first_draw_index)
		#var last_draw_index:int = (first_draw_index + shown_cards) - 1	
		#if last_draw_index == card_view_list.size()-1:
		#	%arrow_scroll_right.visible = false
		#else:
		#	$%arrow_scroll_left.visible = true
		
		update_list_node()
		
	var ci:int = 0
	for view:CardView in card_view_list:
		if _highlighted_view == view:
			view.z_index = 900
		else:
			view.z_index = ci+1
		ci += 1
		
	
	
## Index of first card in list to draw, set via highlighted_index
var first_draw_index:int = 0
## Index of last card in list to draw, set via highlighted_index
var last_draw_index:int = 0

## Emitted whenever highlighted_view/highlighted_index set
signal highlighted_card_set(card:Card)
	
var highlighted_card:Card:get=_get_highlighted_card,set=_set_highlighted_card
func _get_highlighted_card() -> Card:
	return highlighted_view.card if highlighted_view else null
func _set_highlighted_card(val:Card):
	if not val:
		highlighted_view = null
		return
	# Find view for card
	highlighted_view = card_views.get(val)
	
## Emitted whenever currently highlighted card is selected
signal card_selected(card:Card)


## List of cards to display.
## View updated every time this is set
var card_list:Array[Card]:set=_set_card_list
func _set_card_list(val:Array[Card]):
	card_list = val
	update_info()
	
var card_view_list:Array[CardView]:get=_get_card_view_list
func _get_card_view_list() -> Array[CardView]:
	var c_views:Array[CardView] = []
	for node:Node in list_node.get_children():
		if node is CardView: c_views.append(node)
	#c_views.assign(list_node.get_children())
	return c_views
	
var card_views:Dictionary[Card,CardView] = {}
	
func update_info():
	var views_dirty:bool = false
	for existing_card:Card in card_views.keys():
		# Remove old
		if not existing_card in card_list:
			remove_view(existing_card)
			views_dirty = true
		
	for new_card:Card in card_list:
		# Add new
		var existing_view:CardView = card_views.get(new_card)
		if not existing_view:
			add_view(new_card)
			views_dirty = true
			
	# Reorder
	var i:int = 0
	for new_card:Card in card_list:
		# In correct spot
		if card_view_list[i].card == new_card:
			i += 1
			continue
		var view_to_move:CardView = card_views[new_card]
		move_view(view_to_move, i)
		views_dirty = true
		i += 1
	
			
	# Update highlighted
	if _highlighted_index != -1:
		# Old view removed
		if not is_instance_valid(_highlighted_view):
			if _highlighted_index < card_view_list.size():
				highlighted_index = _highlighted_index
			else:
				highlighted_index = card_view_list.size()-1
				
		# Cards reordered
		elif _highlighted_index < card_view_list.size() and  _highlighted_view != card_view_list[_highlighted_index]:
			highlighted_view = _highlighted_view
		update_list_node()
		
	# No existing highlight
	elif auto_highlight and card_view_list:
		highlighted_view = card_view_list[0]
		update_list_node()
			
	elif views_dirty:
		update_list_node()
		
	
		
## Update card positioning in list
func update_list_node():
	var i:int = 0
	
	var card_pos:Vector2 = Vector2.ZERO
	var last_view:CardView = null
	var next_view:CardView = null
	for view:CardView in card_view_list:	
		if i < first_draw_index or card_pos.x > list_node.size.x:
			view.visible = false
			i += 1
			continue
			
		if i == _highlighted_index:
			card_pos += card_highlight_offset
		elif i-1 == _highlighted_index:
			card_pos -= card_highlight_offset
			
		view.visible = true
		view.position = card_pos
			
		last_view = view
		i += 1
		## Update position
		if i < card_view_list.size():
			next_view = card_view_list[i]
			if next_view.card.suit_card_name == view.card.suit_card_name:
				card_pos.x += card_same_sep
			else:
				card_pos.x += card_diff_sep
				
		
				
## Get how many cards will be shown from a given index
func get_shown_card_count(first_i:int, full:bool=false) -> int:
	var i:int = first_i
	
	var card_pos:Vector2 = Vector2.ZERO
	var next_view:CardView = null
	var view:CardView
	while true:
		view = card_view_list[i]
		
			
		if i == _highlighted_index:
			card_pos += card_highlight_offset
		elif i-1 == _highlighted_index:# and i-1 != first_i:
			card_pos -= card_highlight_offset
			

		if (not full and card_pos.x  > list_node.size.x) or \
		 (full and card_pos.x+view.size.x > list_node.size.x):
			break
			
		i += 1
		if i < card_view_list.size():
			next_view = card_view_list[i]
			if next_view.card.suit_card_name == view.card.suit_card_name:
				card_pos.x += card_same_sep
			else:
				card_pos.x += card_diff_sep
		else:
			break
			
	return i-first_i
		
## Create instance of card_view_scene
func instantiate_new_view() -> CardView:
	return card_view_scene.instantiate()
			
## Add a CardView for a specific Card
func add_view(card:Card) -> CardView:
	var existing_view:CardView = card_views.get(card)
	if existing_view:
		Err.warn("CardListView %s attempted to add CardView for Card %s, but it already existed" % [self, card])
		return null
		
	var new_view:CardView = instantiate_new_view()
	
	list_node.add_child(new_view)
	new_view.card = card
	new_view.name = card.to_string()
	card_views[card] = new_view
	return new_view
	
## Remove a CardView for a specified Card
func remove_view(card:Card):
	var existing_view:CardView = card_views.get(card)
	if not existing_view:
		Err.warn("CardListView %s attempted to remove CardView for Card %s, but it didn't exist" % [self, card])
		return
	
	card_views[card].free()
	card_views.erase(card)
	
## Move a card view to a different position in the list
func move_view(card_view:CardView, new_index:int):
	var existing_index:int = card_view_list.find(card_view)
	if existing_index == -1:
		Err.err("Failed to find CardView %s index in list when trying to move" % card_view)
		return
		
	list_node.move_child(card_view, new_index)
	#card_view_list.remove_at(existing_index)
	#card_view_list.insert(new_index, card_view)

func _draw() -> void:
	if draw_allow_selection:
		if allow_selection:
			var r:Rect2 = list_node.get_rect()
			r.position = Vector2.ZERO
			draw_rect(r, g.get_palette_colour(highlight_colour_index), false, 2)
			
	if draw_scroll and not card_views.is_empty():
		# Draw overall scroll line
		var p1:Vector2 = draw_scroll_offset
		var p2:Vector2 = Vector2(list_node.size.x, draw_scroll_offset.y)
		draw_line(p1, p2, g.get_palette_colour(scroll_cursor_colour_index), 2)
		# Draw scroll "cursor"
		var line_diff:float = p2.x - p1.x
		p1.x = p1.x + (( float(first_draw_index)  / float(card_views.size()) ) * line_diff)
		p2.x = p1.x + (( float(last_draw_index)  / float(card_views.size()) ) * line_diff)
		draw_line(p1, p2, g.get_palette_colour(scroll_cursor_colour_index), 4)
	
func _input(ev: InputEvent) -> void:
	
	if allow_selection and not card_view_list.is_empty():
		if highlight_next_action and ev.is_action_pressed(highlight_next_action):
			if highlighted_index == -1:
				highlighted_index = 0
			else:
				highlighted_index = (highlighted_index + 1) % card_view_list.size()
		elif highlight_prev_action and ev.is_action_pressed(highlight_prev_action):
			if highlighted_index == -1 or highlighted_index == 0:
				highlighted_index = card_view_list.size()-1
			else:
				highlighted_index = (highlighted_index - 1) % card_view_list.size()
				
		elif select_action and ev.is_action_pressed(select_action):
			if highlighted_card:
				
				card_selected.emit(highlighted_card)
	
