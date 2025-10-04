@tool
extends Node2D

class_name Level

@export var level_name:String = "LEVEL"

@export var rooms:Array[Room]=[]:set=_set_rooms
func _set_rooms(val:Array[Room]):
	room_dict.clear()
	rooms = val
	for room:Room in rooms:
		room.level = self
		if room_dict.get(room.room_name):
			Err.warn("Found existing Room %s in Level %s" % [room_dict[room.room_name], self])
		room_dict[room.room_name] = room
		
	for node:Node in %rooms.get_children().duplicate():
		var room_node:Room = node as Room
		if not room_node:
			continue
		# Already exists
		if room_node in rooms:
			continue
		room_node.free()
			
	for new_room:Room in rooms:
		# Already in
		if new_room.get_parent() == %rooms:
			continue
			
		if new_room.get_parent():
			new_room.owner = %rooms
			new_room.reparent(%rooms)
		else:
			%rooms.add_child(new_room)
		
var room_dict:Dictionary[String, Room] = {}

@export var start_room_name:String = ""
var room_name:String:get=_get_room_name,set=_set_room_name
func _get_room_name() -> String:
	if not room:
		return ""
	return room.room_name
func _set_room_name(val:String):
	room = room_dict[val]
	
@export_tool_button("Setup Connections") var setup_connections_button = update_room_setup_connections
func update_room_setup_connections():
	var setup_rooms:Array[RoomSetup] = []
	for node:Node in %setup_rooms.get_children():
		if node is RoomSetup:
			setup_rooms.append(node)
			
	for room:RoomSetup in setup_rooms:
		room.update_auto_connections(setup_rooms)

## Current room
var room:Room = null:set=_set_room
func _set_room(val:Room):
	if room:
		room.enabled = false
		if queue_save:
			var save_to_load:SaveData = queue_save
			queue_save = null
			Save.load_from_save(save_to_load)
			
	room = val
	if room:
		room.enabled = true

		
## Whether or not to process this Level
## Use process_locks instead of setting directly
var enabled:bool=true:set=_set_enabled
func _set_enabled(val:bool):
	enabled = val
	if enabled:
		process_mode = Node.PROCESS_MODE_INHERIT
		#visible = true
		#position = Vector2.ZERO
		if room:
			room.update_music()
	else:
		process_mode = Node.PROCESS_MODE_DISABLED
		#visible = false
		#position = Vector2(10_000, 10_000)

## If set > 0, Level processing disabled
## Set by screens, dialogue, etc
var process_locks:int = 0:set=_set_process_locks
func _set_process_locks(val:int):
	
	if val < 0:
		Err.err("Unexpected value for Level %s process_locks: %d" % [self, val])
		process_locks = 0
	else:
		process_locks = val
	if process_locks:
		enabled = false
	else:
		enabled = true
	print("p locks: ",process_locks)
	if process_locks > 1:
		pass

func _ready() -> void:
	if Engine.is_editor_hint():
		return
		
	if g.current_screen: process_locks = 1
	setup()

		
## Create all rooms and their connections
func create_rooms():
	var setup_rooms:Array[RoomSetup] = []
	for node:Node in %setup_rooms.get_children():
		if node is RoomSetup:
			setup_rooms.append(node)
			
	# Make all Rooms
	var new_rooms:Array[Room] = []
	for room_setup:RoomSetup in setup_rooms:
		var new_room:Room
		if room_setup.room_instance:
			Err.warn("Room instance already exists for RoomSetup %s" % room_setup)
			new_room = room_setup.room_instance
			$rooms.remove_child(new_room)
		else:
			new_room = room_setup.create_room()
			
		%rooms.add_child(new_room)
		new_rooms.append(new_room)
			
	# Setup the connections for all rooms
	rooms = new_rooms.duplicate()
	for room_to_update:Room in rooms:
		room_to_update.enabled = false
		room_to_update.update_connections()
		
func setup():
	update_room_setup_connections()
	create_rooms()
	
	if not start_room_name:
		room_name = rooms[0].room_name
	else:
		room_name = start_room_name
		
	g.current_screen_set.connect(_on_current_screen_set)
	g.screen_added.connect(_on_screen_added)
	g.screen_removed.connect(_on_screen_removed)
	
	#DialogueManager.dialogue_started.connect(_on_text_box_dialogue_started)
	#DialogueManager.dialogue_ended.connect(_on_text_box_dialogue_ended)
	
	g.text_box.dialogue_started.connect(_on_text_box_dialogue_started)
	g.text_box.dialogue_ended.connect(_on_text_box_dialogue_ended)
	
## If set, this will be loaded as soon as level becomes enabled
var queue_save:SaveData = null
	
## Get a list of properties that will be saved/loaded.
## Override as required
func get_save_props() -> Array[String]:
	return [
		"room_name"
	#	"process_locks"
	]
	
## Save this Level to a Resource
func save_data() -> LevelData:
	var dat:LevelData = LevelData.new()
	for prop:String in get_save_props():
		var val = get(prop)
		dat.data[prop] = val
		
	for room_name:String in room_dict:
		var room:Room = room_dict[room_name]
		var room_dat:RoomData = room.save_data()
		
		dat.rooms[room_name] = room_dat
	return dat
	
## Load this Level's data from a Resource
func load_data(dat:LevelData):
	for prop:String in dat.data:
		var val = dat.data[prop]
		set(prop, val)
		
	for room_name:String in room_dict:
		var room:Room = room_dict[room_name]
		room.load_data(dat.rooms[room_name])
		
func _on_current_screen_set(_old_screen:Screen):
	pass
func _on_screen_added(_screen:Screen):
	process_locks += 1
	print("SCREEN ADD")
func _on_screen_removed(_screen:Screen):
	process_locks -= 1
	print("SCREEN REM")
		
func _on_text_box_dialogue_started(_res:DialogueResource):
	if g.battle_manager: return
	process_locks += 1
	print("DLG STARTED", _res.resource_path)
	
func _on_text_box_dialogue_ended(_res:DialogueResource):
	if g.battle_manager: return
	process_locks -= 1
	print("DLG ENDED", _res.resource_path)
	
func _to_string() -> String:
	var s:String = "-INV_LVL-"
	if is_instance_valid(self):
		s = level_name
	return s
	
	
