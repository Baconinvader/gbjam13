@tool
extends Node2D

class_name RoomSetup

var pos_i:Vector2i:get=_get_pos_i
func _get_pos_i() -> Vector2i:
	return Vector2i(position)


## Only use to set room_name
@export_file var room_file:String="":set=_set_room_file
func _set_room_file(val:String):
	if not val:
		room_file = val
		return
		
	## RIP we can't use export_file_path as not in GD 4.5
	if val.begins_with("uid:/"):
		var scene:PackedScene = ResourceLoader.load(val)
		val = scene.resource_path

	room_file = val

@export_tool_button("Set Name From File") var set_from_file_button = set_room_name_from_room_file
func set_room_name_from_room_file():
	var r_dirs:PackedStringArray = room_file.rsplit("/",true,1)
	var r_file:String = r_dirs[-1]
	var r_name:String = r_file.split(".")[0]

	if ResourceLoader.exists(room_file):
		room_name = r_name
		
@export_tool_button("Set Scene From File") var set_scene_from_file_button = set_room_scene_name_from_room_file
func set_room_scene_name_from_room_file():
	var r_dirs:PackedStringArray = room_file.rsplit("/",true,1)
	var r_file:String = r_dirs[-1]
	var r_name:String = r_file.split(".")[0]

	if ResourceLoader.exists(room_file):
		room_scene_name = r_name

@export var room_name:String = "r_test_1":set=_set_room_name
func _set_room_name(val:String):
	room_name = val
	if Engine.is_editor_hint() or is_node_ready():
		update_info()
		

var _room_scene_name:String = ""
## Set to room_name by default
@export var room_scene_name:String:get=_get_room_scene_name,set=_set_room_scene_name
func _get_room_scene_name() -> String:
	if _room_scene_name:
		return _room_scene_name
	return room_name
func _set_room_scene_name(val:String):
	_room_scene_name = val
	
	
	
@export var auto_connects:Dictionary[Vector2i,bool] = {
	Vector2i.UP:true,
	Vector2i.DOWN:true,
	Vector2i.LEFT:true,
	Vector2i.RIGHT:true
}

@export var connections:Dictionary[Vector2i,RoomSetup] = {
	Vector2i.UP:null,
	Vector2i.DOWN:null,
	Vector2i.LEFT:null,
	Vector2i.RIGHT:null
}:set=_set_connections
func _set_connections(val:Dictionary[Vector2i,RoomSetup]):
	connections = val
	if Engine.is_editor_hint() or is_node_ready():
		update_info()
		
@export var max_dist:float = 116
		
## Level this RoomSetup is currently part of
var level:Level:get=_get_level
func _get_level() -> Level:
	var prt:Node = get_parent()
	while prt and not prt is Level:
		prt = prt.get_parent()
	if prt and prt is Level:
		return prt
	return null

func _ready() -> void:
	update_info()

func update_auto_connections(setup_rooms:Array[RoomSetup]):
	var bounds_tl:Vector2i = setup_rooms[0].position
	var bounds_br:Vector2i = bounds_tl
	for room_setup:RoomSetup in setup_rooms:
		bounds_tl.x = mini( int(room_setup.position.x), bounds_tl.x)
		bounds_tl.y = mini( int(room_setup.position.y), bounds_tl.y)
		
		bounds_br.x = maxi( int(room_setup.position.x), bounds_br.x)
		bounds_br.y = maxi( int(room_setup.position.y), bounds_br.y)
	
	var new_connections:Dictionary[Vector2i,RoomSetup] = connections.duplicate()
			
	# Not the fastest but w/e
	for dir:Vector2i in auto_connects:
		if not auto_connects[dir]:
			continue
			
		var check_pos:Vector2i = Vector2i(position) + dir
			
		var closest_room:RoomSetup = null
		var closest_room_dist:float = 9999.0
		for room_setup:RoomSetup in setup_rooms:
			if room_setup == self:
				continue
			if sign(room_setup.pos_i-check_pos) == dir:
				var dist = Vector2i(room_setup.pos_i - check_pos).length()
				if dist <= max_dist and dist < closest_room_dist:
					closest_room_dist = dist
					closest_room = room_setup
		
		#connections[dir] = closest_room
		new_connections[dir] = closest_room
	connections = new_connections.duplicate()
		
var room_instance:Room = null

const ROOM_BASE_PATH:String = "res://level/room/"
## Get Room PackedScene from name/path
static func get_scene_from_name(room_name:String) -> PackedScene:
	var path:String = "%s%s.tscn" % [ROOM_BASE_PATH, room_name]
	if ResourceLoader.exists(path):
		var scene = ResourceLoader.load(path)
		return scene
	Err.warn("Unable to find Room at %s" % path)
	return null

## (Re)create the room 
func create_room() -> Room:
	var room_scene:PackedScene = get_scene_from_name(room_scene_name)
	if not room_scene:
		Err.err("Cannot make room for RoomSetup with room_scene_name %s" % room_scene_name)
		return
		
	# Remove old
	var old_connections:Dictionary[Vector2i,Room] = {}
	if is_instance_valid(room_instance):
		old_connections = room_instance.connections
		room_instance.free()
		room_instance = null
		
	room_instance = room_scene.instantiate()
	room_instance.room_name_override = room_name
	room_instance.room_setup = self
	room_instance.level = level
	if old_connections:
		room_instance.connections = old_connections
	
	return room_instance
	

				
func update_info():
	if room_name:
		%room_name.text = room_name
		if _room_scene_name:
			%room_name.text = "%s!" % room_name
	else:
		%room_name.text = "NOROOM"
		
	var con_str:String = ""
	if connections.get(Vector2i.UP): con_str += "U"
	if connections.get(Vector2i.DOWN): con_str += "D"
	if connections.get(Vector2i.LEFT): con_str += "L"
	if connections.get(Vector2i.RIGHT): con_str += "R"
	
	%connections.text = con_str
			
	
