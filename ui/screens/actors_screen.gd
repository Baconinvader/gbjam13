extends Screen

class_name ActorsScreen

## All the Actors in the screen, use update_info to sync with ActorViews
var actors:Array[Actor] = []:set=_set_actors
func _set_actors(val:Array[Actor]):
	actors = val
	#TODO dirty manager
	update_info()

## Speed at which the small actor views changed it's scroll
var small_view_scroll_speed:float = 400.0
var small_view_scroll_tween:Tween

@onready var small_view_scroll_box:ScrollContainer = %small_actor_views_list_base
## Since scroll_vertical is an int and that messes with tweening
var small_view_scroll_vertical_float:float = 0.0:set=_set_small_view_scroll_vertical_float
func _set_small_view_scroll_vertical_float(val:float):
	var old_val:float = small_view_scroll_vertical_float
	small_view_scroll_vertical_float = val
	if small_view_scroll_box and int(small_view_scroll_vertical_float) != int(old_val):
		small_view_scroll_box.scroll_vertical = int(small_view_scroll_vertical_float)


		
## Get all ActorViews
var actor_views:Array[ActorView]:get=_get_actor_views
func _get_actor_views() -> Array[ActorView]:
	var view_list:Array[ActorView] = []
	for child:Node in %actor_views.get_children():
		var view := child as ActorView
		if not view or view.is_queued_for_deletion(): continue
		view_list.append(view)

	return view_list
	
## Get all ActorViews in small_actor_views_list
var small_actor_views:Array[ActorView]:get=_get_small_actor_views
func _get_small_actor_views() -> Array[ActorView]:
	var view_list:Array[ActorView] = []
	for child:Node in %small_actor_views_list.get_children():
		var view := child as ActorView
		if not view or view.is_queued_for_deletion(): continue
		view_list.append(view)

	return view_list
	
## Get the ActorView for an Actor, if one exists
func get_view(actor:Actor) -> ActorView:
	var c_views:Array[ActorView] = actor_views
	for view:ActorView in c_views:
		if view.actor == actor:
			return view
	return null
		
## Add an ActorView for an Actor, calls place_actor_view
func add_actor_view(actor:Actor) -> ActorView:
	var existing_view:ActorView = get_view(actor)
	if existing_view:
		Err.warn("ActorView %s already exists for %s" % [existing_view, actor])
		return existing_view
		
	var actor_view:ActorView
	if actor is EntityActor and actor.entity is Creature:
		actor_view = load("res://ui/detail/creature_view.tscn").instantiate()
		
		var small_view:SmallCreatureActorView = load("res://ui/detail/small_creature_view.tscn").instantiate()
		small_view.actor = actor
		small_view.name = "small_view_%s" % [actor._to_string()]
		place_actor_view(small_view)
	else:
		actor_view = load("res://ui/detail/actor_view.tscn").instantiate()
		
	actor_view.actor = actor
	actor_view.name = "view_%s" % [actor._to_string()]
	place_actor_view(actor_view)
	return actor_view
		
## Take a (new) ActorView and position it on the Screen
func place_actor_view(actor_view:ActorView):
	
	if actor_view is SmallCreatureActorView:
		%small_actor_views_list.add_child(actor_view)
		actor_view.is_active_changed.connect(_on_small_actor_view_is_active_changed)
	else:
		%actor_views.add_child(actor_view)
	
func _on_small_actor_view_is_active_changed(view:SmallCreatureActorView, old_val:bool):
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
	

	



func _ready() -> void:
	super()
	setup.call_deferred()
	
func setup():
	update_info()
	g.stage_manager.stage_started.connect(_on_stage_started)
	
func _on_stage_started(stage:Stage):
	if not stage.obj: return

	%stage_info.text = "%s" % stage
	update_details()
	

## SHow all actors
func show_all():
	%actor_views.visible = true
	for view:ActorView in actor_views:
		view.visible = true

## Update shown nodes to only show footer/details for single object
func show_detail_for_actor(actor:Actor):
	for view:ActorView in actor_views:
		view.show_footer = false
		
	var show_view:ActorView = get_view(actor)
	show_view.show_footer = true

## Update highlighted views to only show highlight for single object
func show_highlight_for_actor(actor:Actor):
	for view:ActorView in actor_views:
		view.show_footer = false
		
	var show_view:ActorView = get_view(actor)
	show_view.highlighted = true


## Update shown Nodes to show something in particular
func show_obj(obj:Object):
	if not obj:
		%actor_views.visible = false
		return
		
	if obj is Room:
		%actor_views.visible = false
		return
		
	if obj is Actor:
		%actor_views.visible = true
		for view:ActorView in actor_views:
			view.visible = false	
			
		var show_view:ActorView = get_view(obj)
		show_view.visible = true

func update_info():
	%details.visible = false
	
	
	# Ensure our views are up to date
	
	# Use c_actors as an Actor
	var c_actors:Array[Actor] = actors
	var c_views:Array[ActorView] = actor_views
	var c_small_views:Array[ActorView] =  small_actor_views
	
	var actors_to_add:Array[Actor] = []
	for actor:Actor in c_actors:
		var view = get_view(actor)
		if not view or view.is_queued_for_deletion():
			actors_to_add.append(actor)
	
	var views_to_remove:Array[ActorView] = []
	for view:ActorView in c_views + c_small_views:
		if not view.actor or not is_instance_valid(view.actor) or \
		view.actor.is_queued_for_deletion() or not view.actor in c_actors:
			# Bit of a hack
			var small_view := view as SmallCreatureActorView
			if small_view:
				small_view.is_active_changed.disconnect(_on_small_actor_view_is_active_changed)
				
			views_to_remove.append(view)
			
			
	for actor:Actor in actors_to_add:
		add_actor_view(actor)
	for view:ActorView in views_to_remove:
		view.queue_free()
		
	update_details()
		
func update_details(det_string:String = "\n"):
	%details.text = det_string
		
func get_stages() -> Array[Stage]:
	var stages:Array[Stage] = []
	for actor:Actor in actors:
		var actor_stages:Array[Stage] = actor.get_stages()
		# Auto-set obj
		for stage:Stage in actor_stages:
			if not stage.obj: stage.obj = actor
		stages.append_array(actor_stages)
		
	return stages
	
