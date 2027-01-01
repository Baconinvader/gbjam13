extends Control

class_name CombatantActorViewList

@export var highlight_colour_index:G.PaletteColour = G.PaletteColour.PURPLE

## Control to use for the combatant list
@export_node_path("Control") var list_node_path:NodePath = NodePath("hor_list")
var list_node:Control:get=_get_list_node
func _get_list_node() -> Control:
	return get_node(list_node_path)
	
## Base PackedScene to use for Combatant
@export var combatant_view_scene:PackedScene = preload("res://ui/battle/combatant_actor_view.tscn")

	
var highlighted_view:CombatantActorView = null:get=_get_highlighted_view,set=_set_highlighted_view
var _highlighted_view:CombatantActorView = null
func _get_highlighted_view() -> CombatantActorView:
	return _highlighted_view
func _set_highlighted_view(val:CombatantActorView):
	_highlighted_view = val
	_highlighted_index = combatant_view_list.find(_highlighted_view)
	update_highlight_info()
		
var highlighted_index:int:get=_get_highlighted_index,set=_set_highlighted_index
var _highlighted_index:int = -1
func _get_highlighted_index() -> int:
	return _highlighted_index
func _set_highlighted_index(val:int):
	old_highlighted_index = _highlighted_index
	_highlighted_index = val
	_highlighted_view = combatant_view_list[_highlighted_index] if _highlighted_index != -1 else null
	update_highlight_info()
	
var old_highlighted_index = -1
func update_highlight_info():
	highlighted_combatant_set.emit(highlighted_combatant)
	if _highlighted_view:
		_highlighted_view.grab_focus()
		update_list_node()
		
	
## Emitted whenever highlighted_view/highlighted_index set
signal highlighted_combatant_set(combatant:Combatant)
	
var highlighted_combatant:Combatant:get=_get_highlighted_combatant,set=_set_highlighted_combatant
func _get_highlighted_combatant() -> Combatant:
	return highlighted_view.combatant if highlighted_view else null
func _set_highlighted_combatant(val:Combatant):
	if not val:
		highlighted_view = null
		return
	# Find view for combatant
	highlighted_view = combatant_views.get(val)

	
## List of combatants to display.
## View updated every time this is set
var combatant_list:Array[Combatant]:set=_set_combatant_list
func _set_combatant_list(val:Array[Combatant]):
	combatant_list = val
	update_info()
	
var combatant_view_list:Array[CombatantActorView]:get=_get_combatant_view_list
func _get_combatant_view_list() -> Array[CombatantActorView]:
	var c_views:Array[CombatantActorView] = []
	for node:Node in list_node.get_children():
		if node is CombatantActorView: c_views.append(node)
	return c_views
	
var combatant_views:Dictionary[Combatant,CombatantActorView] = {}
	
func update_info():
	var views_dirty:bool = false
	for existing_combatant:Combatant in combatant_views.keys():
		# Remove old
		if not existing_combatant in combatant_list:
			remove_view(existing_combatant)
			views_dirty = true
		
	for new_combatant:Combatant in combatant_list:
		# Add new
		var existing_view:CombatantActorView = combatant_views.get(new_combatant)
		if not existing_view:
			add_view(new_combatant)
			views_dirty = true
			
	# Reorder
	var i:int = 0
	for new_combatant:Combatant in combatant_list:
		# In correct spot
		if combatant_view_list[i].combatant == new_combatant:
			i += 1
			continue
		var view_to_move:CombatantActorView = combatant_views[new_combatant]
		move_view(view_to_move, i)
		views_dirty = true
		i += 1
	
			
	# Update highlighted
	if _highlighted_index != -1:
		# Old view removed
		if not is_instance_valid(_highlighted_view):
			if _highlighted_index < combatant_view_list.size():
				highlighted_index = _highlighted_index
			else:
				highlighted_index = combatant_view_list.size()-1
				
		# Combatants reordered
		elif _highlighted_index < combatant_view_list.size() and  _highlighted_view != combatant_view_list[_highlighted_index]:
			highlighted_view = _highlighted_view
		update_list_node()
		

	elif views_dirty:
		update_list_node()
		
## Use to update information regarding list node
## Override as required
func update_list_node():
	queue_redraw()
		
## Create instance of combatant_view_scene
func instantiate_new_view() -> CombatantActorView:
	return combatant_view_scene.instantiate()
			

## Place CombatantActorView
func place_view(combatant_view:CombatantActorView) -> CombatantActorView:
	list_node.add_child(combatant_view)
	combatant_views[combatant_view.combatant] = combatant_view
	return combatant_view
	
## Add a new CombatantActorView for a specific Combatant
func add_view(combatant:Combatant) -> CombatantActorView:
	var existing_view:CombatantActorView = combatant_views.get(combatant)
	if existing_view:
		Err.warn("CombatantActorViewList %s attempted to add CombatantActorView for Combatant %s, but it already existed" % [self, combatant])
		return null
		
	var new_view:CombatantActorView = instantiate_new_view()
	new_view.combatant = combatant
	
	place_view(new_view)
	return new_view
	
## Remove a CombatantActorView for a specified Combatant
func remove_view(combatant:Combatant):
	var existing_view:CombatantActorView = combatant_views.get(combatant)
	if not existing_view:
		Err.warn("CombatantActorViewList %s attempted to remove CombatantActorView for Combatant %s, but it didn't exist" % [self, combatant])
		return
	
	combatant_views[combatant].free()
	combatant_views.erase(combatant)
	
## Move a combatant view to a different position in the list
func move_view(combatant_view:CombatantActorView, new_index:int):
	var existing_index:int = combatant_view_list.find(combatant_view)
	if existing_index == -1:
		Err.err("Failed to find CombatantActorView %s index in list when trying to move" % combatant_view)
		return
		
	list_node.move_child(combatant_view, new_index)

func _draw() -> void:
	if _highlighted_view:
		var r:Rect2 = _highlighted_view.get_rect()
		draw_rect(r, g.get_palette_colour(highlight_colour_index), false, 2)
