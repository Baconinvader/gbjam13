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
		
var room_dict:Dictionary = {}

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
	room = val
	if room:
		room.enabled = true

func _ready() -> void:
	if Engine.is_editor_hint():
		return
		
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
	for room:Room in rooms:
		room.enabled = false
		room.update_connections()
		
func setup():
	update_room_setup_connections()
	create_rooms()
	
	if not start_room_name:
		room_name = rooms[0].room_name
	else:
		room_name = start_room_name
		
	
	
func _to_string() -> String:
	var s:String = "-INV_LVL-"
	if is_instance_valid(self):
		s = level_name
	return s
	
	
