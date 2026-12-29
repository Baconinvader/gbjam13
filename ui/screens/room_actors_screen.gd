extends ActorsScreen

class_name RoomActorsScreen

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
		
func _on_room_entities_changed(_added:Array, _removed:Array):
	update_info()
	
func _on_stage_started(stage:Stage):
	if not room: return
	
	if not stage.obj: return
	
	#show_all()
	if stage.actor:#entity and stage.entity in room.entities:
		#show_obj(stage.entity)
		show_detail_for_actor(stage.actor)
		#show_detail_for_entity(stage.entity)
		
	#if stage.room == room:
	#	show_obj(stage.room)
	
	super(stage)

func show_all():
	if not room: return
	super()
	
func show_obj(obj:Object):
	if not room: return
	super(obj)
	
func update_info():
	%details.visible = false
	if not room:
		%scenary.texture = null
		%bg.texture = null
		%fg.texture = null
		
		%room_name.text = "[NOROOM]"
		%details.text = ""
		for view in actor_views:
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
	entities = room.c_entities
	super()
	
func update_details(det_string:String = "\n"):
	if g.stage_manager.current_stage and g.stage_manager.current_stage.room == room:
		det_string += "> "
	det_string += "%s\n" % room.room_name
	
	for ent:Entity in entities:
		if g.stage_manager.current_stage and g.stage_manager.current_stage.entity == ent:
			det_string += "> "
		det_string += "%s\n" % ent.entity_name
	super(det_string)
