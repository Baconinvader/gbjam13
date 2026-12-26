extends Control

class_name EntitiesScreen

## Speed at which the small entity views changed it's scroll
var small_view_scroll_speed:float = 400.0
var small_view_scroll_tween:Tween

@onready var small_view_scroll_box:ScrollContainer = %small_entity_views_list_base
## Since scroll_vertical is an int and that messes with tweening
var small_view_scroll_vertical_float:float = 0.0:set=_set_small_view_scroll_vertical_float
func _set_small_view_scroll_vertical_float(val:float):
	var old_val:float = small_view_scroll_vertical_float
	small_view_scroll_vertical_float = val
	if small_view_scroll_box and int(small_view_scroll_vertical_float) != int(old_val):
		small_view_scroll_box.scroll_vertical = int(small_view_scroll_vertical_float)

var room:Room:set=_set_room
func _set_room(val:Room):
	var old_val:Room = room
	if room:
		room.entities_changed.disconnect(_on_room_entities_changed)
	room = val
	if room:
		room.entities_changed.connect(_on_room_entities_changed)
		
	if old_val != room:
		update_info()
		
## Get all EntityViews
var entity_views:Array[EntityView]:get=_get_entity_views
func _get_entity_views() -> Array[EntityView]:
	var view_list:Array[EntityView] = []
	for child:Node in %entity_views.get_children():
		var view := child as EntityView
		if not view or view.is_queued_for_deletion(): continue
		view_list.append(view)

	return view_list
	
## Get all EntityViews in small_entity_views_list
var small_entity_views:Array[EntityView]:get=_get_small_entity_views
func _get_small_entity_views() -> Array[EntityView]:
	var view_list:Array[EntityView] = []
	for child:Node in %small_entity_views_list.get_children():
		var view := child as EntityView
		if not view or view.is_queued_for_deletion(): continue
		view_list.append(view)

	return view_list
	
## Get the ENtityView for an Entity, if one exists
func get_view(entity:Entity) -> EntityView:
	var c_views:Array[EntityView] = entity_views
	for view:EntityView in c_views:
		if view.entity == entity:
			return view
	return null
		
## Add an EntityView for an Entity
func add_entity(entity:Entity) -> EntityView:
	var existing_view:EntityView = get_view(entity)
	if existing_view:
		Err.warn("EntityView %s already exists for %s" % [existing_view, entity])
		return existing_view
		
	var new_view:EntityView
	if entity is Creature:
		new_view = load("res://ui/detail/creature_view.tscn").instantiate()
		
		var small_view:SmallCreatureView = load("res://ui/detail/small_creature_view.tscn").instantiate()
		small_view.entity = entity
		small_view.name = "small_view_%s" % [entity._to_string()]
		%small_entity_views_list.add_child(small_view)
		
		small_view.is_active_changed.connect(_on_small_entity_view_is_active_changed)
		
	else:
		new_view = load("res://ui/detail/entity_view.tscn").instantiate()
		
	
	new_view.entity = entity
	
	new_view.name = "view_%s" % [entity._to_string()]
	
	%entity_views.add_child(new_view)
	return new_view
		
func _on_small_entity_view_is_active_changed(view:SmallCreatureView, old_val:bool):
	if old_val: return
	
	var r:Rect2 = small_view_scroll_box.get_rect()
	var end_y:float = r.size.y
	
	# Ensure view is visible via scroll
	if view.get_rect().end.y > end_y:
		var new_scroll_y:float = (view.get_rect().end.y - end_y)
		set_small_views_scroll(new_scroll_y)
		
	if view.position.y - small_view_scroll_vertical_float < 0.0:
		var new_scroll_y:float = view.position.y
		set_small_views_scroll(new_scroll_y)
		
func set_small_views_scroll(val:float):
	if small_view_scroll_tween:
		small_view_scroll_tween.kill()
	var diff:float = val - small_view_scroll_box.scroll_vertical
	small_view_scroll_tween = create_tween()
	#scroll_box.scroll_vertical = val
	small_view_scroll_tween.tween_property(self, "small_view_scroll_vertical_float", val, diff/small_view_scroll_speed)
	

	

func _on_room_entities_changed(_added:Array, _removed:Array):
	#for add_ent:Entity in added:
	#	pass
		
	#for rem_ent:Entity in removed:
	#	pass
	update_info()

func _ready() -> void:
	setup.call_deferred()
	
func setup():
	update_info()
	g.stage_manager.stage_started.connect(_on_stage_started)
	
func _on_stage_started(stage:Stage):
	if not room: return
	if not stage.obj: return
	
	#show_all()
	if stage.entity and stage.entity in room.entities:
		#show_obj(stage.entity)
		show_detail_for_entity(stage.entity)
		
	#if stage.room == room:
	#	show_obj(stage.room)
		
	%stage_info.text = "%s" % stage
	update_details()
	

## SHow all entities
func show_all():
	if not room: return
	%entity_views.visible = true
	for view:EntityView in entity_views:
		view.visible = true

## Update shown nodes to only show footer/details for single object
func show_detail_for_entity(ent:Entity):
	for view:EntityView in entity_views:
		view.show_footer = false
		
	var show_view:EntityView = get_view(ent)
	show_view.show_footer = true

## Update shown Nodes to show something in particular
func show_obj(obj:Object):
	if not room: return
	if not obj:
		%entity_views.visible = false
		return
		
	if obj is Room:
		%entity_views.visible = false
		return
		
	if obj is Entity:
		%entity_views.visible = true
		for view:EntityView in entity_views:
			view.visible = false	
			
		var show_view:EntityView = get_view(obj)
		show_view.visible = true

func update_info():
	%details.visible = false
	if not room:
		%scenary.texture = null
		%bg.texture = null
		%fg.texture = null
		
		%room_name.text = "[NOROOM]"
		%details.text = ""
		for view in entity_views:
			view.queue_free()
		return
		
	%scenary.texture = room.scenary_tex
	%bg.texture = room.bg_tex
	if %bg.texture:
		%fg.texture = room.fg_tex
	else:
		%fg.texture = null
	%room_name.text = room.pretty_name
	
	# Ensure our views are up to date
	
	# Use c_entities as an Entity may be exitING Room entities node
	var c_ents:Array[Entity] = room.c_entities 
	var c_views:Array[EntityView] = entity_views
	var c_small_views:Array[EntityView] =  small_entity_views
	
	var ents_to_add:Array[Entity] = []
	for ent:Entity in c_ents:
		var view = get_view(ent)
		if not view or view.is_queued_for_deletion():
			ents_to_add.append(ent)
	
	var views_to_remove:Array[EntityView] = []
	for view:EntityView in c_views + c_small_views:
		if not view.entity or not is_instance_valid(view.entity) or \
		view.entity.is_queued_for_deletion() or not view.entity in c_ents:
			# Bit of a hack
			var small_view := view as SmallCreatureView
			if small_view:
				small_view.is_active_changed.disconnect(_on_small_entity_view_is_active_changed)
				
			views_to_remove.append(view)
			
			
	for ent:Entity in ents_to_add:
		add_entity(ent)
	for view:EntityView in views_to_remove:
		view.queue_free()
		
	update_details()
		
func update_details():
	var det_string:String = "\n"
	if g.stage_manager.current_stage and g.stage_manager.current_stage.room == room:
		det_string += "> "
	det_string += "%s\n" % room.room_name
	
	for ent:Entity in room.entities:
		if g.stage_manager.current_stage and g.stage_manager.current_stage.entity == ent:
			det_string += "> "
		det_string += "%s\n" % ent.entity_name
	%details.text = det_string
		
	
