@tool
extends Node2D

class_name RoomSetup

## Used for auto-positioning of non-base Rooms
const NON_BASE_ROOM_DIST:float = 48.0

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

	var existing_names:Array[String]
	for child:Node in %setup_rooms.get_children():
		var r_child := child as RoomSetup
		if not r_child or r_child == self:
			continue
		existing_names.append(r_child.room_name)
	
	# Ensure unique
	var suffix:int = 1
	var rn_suffix = r_name
	while rn_suffix in existing_names:
		suffix += 1
		rn_suffix = r_name + ("_%d" % suffix)
	if suffix > 1:
		r_name = rn_suffix

	if ResourceLoader.exists(room_file):
		room_name = r_name
		
@export_tool_button("Set Node Name From File") var set_node_from_file_button = set_room_node_from_room_file
func set_room_node_from_room_file():
	var r_dirs:PackedStringArray = room_file.rsplit("/",true,1)
	var r_file:String = r_dirs[-1]
	var r_name:String = r_file.split(".")[0]
	
	var short_name:String = ""
	for word in r_name.split("_"):
		var w:String = word[0] + word[-1] if word.length() >= 2 else (word[0] if word else "")
		short_name += w+"_"
	short_name = short_name.trim_suffix("_")
	
	# Ensure unique
	var suffix:int = 1
	var sn_suffix = short_name
	while name != sn_suffix and %setup_rooms.get_node_or_null(sn_suffix):
		suffix += 1
		sn_suffix = short_name + ("_%d" % suffix)
		
	if suffix > 1:
		short_name += "_%d" % suffix
	name = short_name
		
@export_tool_button("Set Scene From File") var set_scene_from_file_button = set_room_scene_name_from_room_file
func set_room_scene_name_from_room_file():
	var r_dirs:PackedStringArray = room_file.rsplit("/",true,1)
	var r_file:String = r_dirs[-1]
	var r_name:String = r_file.split(".")[0]

	if ResourceLoader.exists(room_file):
		room_scene_name = r_name
		
@export_tool_button("Set All And Refresh") var set_all_from_file_button = set_all_from_room_file
func set_all_from_room_file():
	set_room_name_from_room_file()
	set_room_node_from_room_file()
	set_room_scene_name_from_room_file()
	level.update_room_setup_connections()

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
	if ResourceLoader.exists( get_scene_path_from_name(_room_scene_name) ):
		room_scene = get_scene_from_name(_room_scene_name)
		
		dummy_room = room_scene.instantiate()
	else:
		room_scene = null
		dummy_room = null
	
var room_scene:PackedScene 
## Loaded but unready instance of this RoomSetup's Room scene,
## NOT room_instance
var dummy_room:Room = null:set=_set_dummy_room
func _set_dummy_room(val:Room):
	dummy_room = val
	update_info()
	
@export var is_base:bool:get=_get_is_base,set=_set_is_base
func _get_is_base() -> bool:
	return dummy_room.is_base if dummy_room else true
# Just to avoid read-only error
func _set_is_base(val:bool):
	pass
	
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
	Vector2i.RIGHT:null,
	
	# use for non-base
	Vector2i(-1,-1):null,
	Vector2i(1,-1):null,
	Vector2i(-1,1):null,
	Vector2i(1,1):null
}:set=_set_connections
func _set_connections(val:Dictionary[Vector2i,RoomSetup]):
	connections = val
	if Engine.is_editor_hint() or is_node_ready():
		update_info()
		
## The type used for each connection (default is "move")
@export var connection_types:Dictionary[Vector2i, Room.ConnectionType] = {
	Vector2i.UP:Room.ConnectionType.MOVE,
	Vector2i.DOWN:Room.ConnectionType.MOVE,
	Vector2i.LEFT:Room.ConnectionType.MOVE,
	Vector2i.RIGHT:Room.ConnectionType.MOVE
}:set=_set_connection_types
func _set_connection_types(val:Dictionary[Vector2i, Room.ConnectionType]):
	connection_types = val
	if Engine.is_editor_hint() or is_node_ready():
		update_info()
		
## Use to easily hook up rooms without messing with connections var,
## use Reset Non-Base button with it
@export_node_path("RoomSetup") var non_base_path_tr = NodePath("")
@export_node_path("RoomSetup") var non_base_path_tl = NodePath("")
@export_node_path("RoomSetup") var non_base_path_bl = NodePath("")
@export_node_path("RoomSetup") var non_base_path_br = NodePath("")

		
@export_tool_button("Reset Non-Base") var reset_non_base_connections_button = reset_non_base_connections
func reset_non_base_connections():
	
	var dirs:Array[Vector2i] = [Vector2i(-1,-1), Vector2i(1,-1), Vector2i(-1,1), Vector2i(1,1)]
	var i:int = 0
	for path_n in [non_base_path_tl, non_base_path_tr, non_base_path_bl, non_base_path_br]:
		
		var dir:Vector2i = dirs[i]
		i += 1
		
		if not path_n:
			connections[dir] = null
			continue
		
		var path := path_n as NodePath
		if path.is_empty(): continue
		connections[dir] = get_node(path)
	
	for dir:Vector2i in connections:
		var con:RoomSetup = connections[dir]
		if not con:continue
		
		if not con.is_base:
			var offset:Vector2 = Vector2(dir)*NON_BASE_ROOM_DIST
			con.position = position + offset
		
@export var max_dist:float = 512
		
## Level this RoomSetup is currently part of
var level:Level:get=_get_level
func _get_level() -> Level:
	var prt:Node = get_parent()
	while prt and not prt is Level:
		prt = prt.get_parent()
	if prt and prt is Level:
		return prt
	return null

## child index of first external child
## NOTE: I don't think this works...
var external_child_index:int:get=_get_external_child_index
func _get_external_child_index() -> int:
	if not is_node_ready():
		printerr("%s attempted to get external_child_index before being ready" % self)
		return -1
	return %connections.get_index()+1
	
## All manually added children to this RoomSetup
var external_children:Array[Node]:get=_get_external_children
func _get_external_children() -> Array[Node]:
	var exts:Array[Node] = []
	for child:Node in get_children(false):
		if is_external_child(child):
			exts.append(child)
	return exts

const INTERNAL_NODE_NAMES:Array[String] = ["icon", "room_bg", "room_world_icon",
"room_name", "room_node_name", "connections"]
## Whether this node is manually added
func is_external_child(node:Node) -> bool:
	if is_ancestor_of(node):
		if (not node is TextureRect) and (not node is Label):
			# Must be external as RoomSetup only has certain child types
			return true
			
		# Redundant?
		if node.name in INTERNAL_NODE_NAMES:
			return false
	
	elif dummy_room and dummy_room.is_ancestor_of(node):
		return false
	
	
	
	return true

func _ready() -> void:
	update_info()
	
	if Engine.is_editor_hint():
		## Ensure external children valid
		for child:Node in get_children(false):
			if is_external_child(child):
				if not child in external_children_list:
					#print("add ext: ",child)
					add_external_child(child)
			else:
				if child in external_children_list:
					#print("rem ext: ",child)
					remove_external_child(child)
	else:
		external_children_list = external_children.duplicate()
			

func update_auto_connections(setup_rooms:Array[RoomSetup]):
	var bounds_tl:Vector2i = setup_rooms[0].position
	var bounds_br:Vector2i = bounds_tl
	for room_setup:RoomSetup in setup_rooms:
		if not room_setup.is_base: continue
		bounds_tl.x = mini( int(room_setup.position.x), bounds_tl.x)
		bounds_tl.y = mini( int(room_setup.position.y), bounds_tl.y)
		
		bounds_br.x = maxi( int(room_setup.position.x), bounds_br.x)
		bounds_br.y = maxi( int(room_setup.position.y), bounds_br.y)
	
	var new_connections:Dictionary[Vector2i,RoomSetup] = connections.duplicate()
			
	# Not the fastest but w/e
	if is_base:
		for dir:Vector2i in auto_connects:
			if not auto_connects[dir]:
				continue
				
			var check_pos:Vector2i = Vector2i(position) + dir
				
			var closest_room:RoomSetup = null
			var closest_room_dist:float = 9999.0
			for room_setup:RoomSetup in setup_rooms:
				if room_setup == self or not room_setup.is_base:
					continue
				if sign(room_setup.pos_i-check_pos) == dir:
					var dist = Vector2i(room_setup.pos_i - check_pos).length()
					if dist <= max_dist and dist < closest_room_dist:
						closest_room_dist = dist
						closest_room = room_setup
		
			#connections[dir] = closest_room
			new_connections[dir] = closest_room
	
	# So we don't overwrite non-auto connections
	for auto_dir:Vector2i in new_connections:
		connections[auto_dir] = new_connections[auto_dir]
	#connections = new_connections.duplicate()
	
	update_info()
	
	queue_redraw()

## Actual Room associated with this RoomSetup
var room_instance:Room = null:set=_set_room_instance
func _set_room_instance(val:Room):
	room_instance = val
	if room_instance: room_instance_created.emit()
	
## A record of all the children added manually to this RoomSetup,
## including those currently under room_instace
var external_children_list:Array[Node] = []

## Emitted when room_instance set non-null
signal room_instance_created()


const ROOM_BASE_PATH:String = "res://level/room/"

static func get_scene_path_from_name(room_name:String) -> String:
	var path:String = "%s%s.tscn" % [ROOM_BASE_PATH, room_name]
	if ResourceLoader.exists(path): return path
	
	for tld:String in DirAccess.get_directories_at(ROOM_BASE_PATH):
		path = "%s%s/%s.tscn" % [ROOM_BASE_PATH, tld, room_name]
		if ResourceLoader.exists(path):return path
		
	return path

## Get Room PackedScene from name/path
static func get_scene_from_name(room_name:String) -> PackedScene:
	var path:String = get_scene_path_from_name(room_name)
	if ResourceLoader.exists(path):
		var scene = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
		return scene
		
	var err_msg:String = "Unable to find Room at %s" % path
	if Engine.is_editor_hint(): printerr(err_msg)
	else: Err.warn(err_msg)
	return null

## (Re)create the room 
func create_room(force_recreate:bool=false) -> Room:
	
	if force_recreate: room_scene = null
	if not room_scene and room_scene_name:
		room_scene =  get_scene_from_name(room_scene_name)
		
	if room_scene and room_file != room_scene.resource_path:
		room_scene =  get_scene_from_name(room_scene_name)
	
	if not room_scene:
		Err.err("Cannot make room for RoomSetup with room_scene_name %s" % room_scene_name)
		return
		
	# Remove old
	var old_connections:Dictionary[Vector2i,Room] = {}
	if is_instance_valid(room_instance):
		old_connections = room_instance.connections
		
		## Move externals back
		for ext:Node in external_children_list:
			if not room_instance.is_ancestor_of(ext):
				printerr("(From inst) Expected %s to be child of %s, but it has parent %s" % [ext, room_instance, ext.get_parent()])
				continue
			ext.reparent(self)
		
		room_instance.free()
		room_instance = null
		
	room_instance = room_scene.instantiate()
	
	room_instance.name = "room_%s" % name
	if not room_instance.room_name_override:
		room_instance.room_name_override = room_name
		

	room_instance.room_setup = self
	room_instance.level = level
	if old_connections:
		room_instance.connections = old_connections
		
	room_instance.connection_types = connection_types
	
	## Move externals over
	for ext:Node in external_children_list.duplicate():
		if not self.is_ancestor_of(ext):
			printerr("(To inst) Expected %s to be child of %s, but it has parent %s" % [ext, self, ext.get_parent()])
			continue
			
		#print("adding", ext)
		if ext is Entity:
			var room_entities_node:Node = room_instance.get_node("%entities")
			ext.reparent(room_entities_node)
			room_entities_node.add_child(ext)
		else:
			ext.reparent(room_instance)
			room_instance.add_child(ext)
		
	
	return room_instance
	
func update_name_pos():
	var room_name_pos:Vector2 = Vector2(-%room_name.size.x * 0.5, -%room_name.size.y)
	%room_name.position = room_name_pos
	
	var room_node_name_pos:Vector2 = Vector2(-%room_node_name.size.x*0.5, 24.0-(%room_node_name.size.y*0.5) )
	%room_node_name.position = room_node_name_pos
				
func update_info():
	if not get_node_or_null("room_name"): return # or not get_node_or_null("room_bg"): return
	
	if room_name:
		%room_name.text = room_name
		
		if _room_scene_name:
			%room_name.text += "!"
		if not is_base:
			%room_name.text += "X"
			
		var name_node_text:String = name
		if name_node_text.length() > 8:
			name_node_text = name_node_text.insert( int(name_node_text.length()/2), "\n" )
		%room_node_name.text = "%s" % name_node_text
		update_name_pos.call_deferred()
		
	else:
		%room_name.text = "NOROOM"
		%room_node_name.text = ""
		
	if not dummy_room or not dummy_room.bg_tex:
		%room_bg.texture = null
	else:
		%room_bg.texture = dummy_room.bg_tex
		
	if not dummy_room or not dummy_room.world_tex:
		%room_world_icon.texture = null
	else:
		%room_world_icon.texture = dummy_room.world_tex
		
	if is_base:
		modulate.a = 1.0
	else:
		modulate.a = 0.5
		
	var con_str:String = ""
	#if connections.get(Vector2i.UP): con_str += "U"
	#if connections.get(Vector2i.DOWN): con_str += "D"
	#if connections.get(Vector2i.LEFT): con_str += "L"
	#if connections.get(Vector2i.RIGHT): con_str += "R"
	
	%connections.text = con_str
	queue_redraw()
	
	
## Get all Entities in dummy room and as direct children to this RoomSetup
func get_all_entities() -> Array[Entity]:
	var ents:Array[Entity]
	if dummy_room:
		for child:Node in dummy_room.get_node("%entities").get_children():
			var ent := child as Entity
			if not ent: continue
			ents.append(ent)
	
	var i:int = 0
	for child:Node in get_children():
		if not is_external_child(child): continue
		i += 1
		var ent := child as Entity
		if not ent: continue
		ents.append(ent)
		
	return ents
	
## Get certain non-entity children
func get_all_misc() -> Array[Node]:
	var nodes:Array[Node] = []
	
	var i:int = 0
	for child:Node in get_children():
		if not is_external_child(child): continue
		i += 1
		nodes.append(child)

	return nodes
	
func _draw() -> void:
	
	for dir:Vector2i in connections:
		var room:RoomSetup = connections[dir]
		if not room:
			continue
			
		draw_line(Vector2.ZERO, room.position-position, Color.BLACK, 1.0)
			
		var dist:float = Vector2(room.position - position).length()
		var con_type:Room.ConnectionType = connection_types.get(dir, Room.ConnectionType.MOVE)
		var rel_pos:Vector2 = room.position-position
		var con_col:Color = Color.WHITE
		match con_type:
			Room.ConnectionType.MOVE:
				con_col = Color.WHITE
				draw_line(Vector2.ZERO, rel_pos, con_col, 3.0)
			Room.ConnectionType.TELEPORT:
				con_col = Color.GREEN
				draw_dashed_line(Vector2.ZERO, rel_pos, con_col, -3.0, 4.0)
				
		
		var center:Vector2 = rel_pos*0.5
		draw_arc(center, 16.0, rel_pos.angle()-(PI*0.5), rel_pos.angle()+(PI*0.5), 3, con_col, 4, false)
			
	for ent:Entity in get_all_entities():
		if not ent.static_sprite_node: continue
		
		var r:Rect2 = %room_bg.get_rect()
		r.position += %icon.position
		draw_texture_rect(ent.world_tex, r, false)
			
	draw_symbols()
		
## Draw Entity symbols
func draw_symbols():
	var cols:int = 4
	var size:Vector2 = Vector2(16,16)
	var symbol_draw_rect:Rect2 = Rect2(Vector2.ZERO, size)
	var base_pos:Vector2 = Vector2(%icon.position.x, %icon.get_rect().end.y + 16)
	
	var col:int = 0
	var row:int = 0
	for node:Node in get_all_entities() + get_all_misc():
		
		var symbol_tex:Texture2D = null
		
		if node is Entity:
			symbol_tex = preload("res://res/gfx/int/int_symbol_entity.tres")
			if node is Creature: symbol_tex = preload("res://res/gfx/int/int_symbol_character.tres")
			elif node is Trigger: symbol_tex = preload("res://res/gfx/int/int_symbol_trigger.tres")
			
		if not symbol_tex: continue
		
		var pos:Vector2 = base_pos + Vector2(col*size.x, row*size.y)
		symbol_draw_rect.position = pos
		
		
		draw_texture_rect(symbol_tex, symbol_draw_rect, false)
		if not is_external_child(node):
			draw_texture_rect(preload("res://res/gfx/int/int_symbol_internal.tres"), symbol_draw_rect, false)
		
		
		col += 1
		while col >= cols:
			col -= cols
			row += 1



func add_external_child(node:Node):
	if external_children_list and node in external_children_list:
		printerr("%s attempted to add external child %s, but it was already in external children (%s)" % [self, node, external_children])
		print_stack()
		return
		
	external_children_list.append(node)
	#print(self," add ",external_children_list)
	if "visible" in node:
		node.visible = false
		
func remove_external_child(node:Node):
	if not external_children_list or not node in external_children_list:
		printerr("%s attempted to remove external child %s, but it was not in external children (%s)" % [self, node, external_children])
		print_stack()
		return
		
	external_children_list.erase(node)
	#print(self," erase ",external_children_list)

func _on_child_entered_tree(node: Node) -> void:
	# Prevent messing with internal
	if not is_node_ready(): return
	
	if is_external_child(node): add_external_child(node)
		
	queue_redraw()


func _on_child_exiting_tree(node: Node) -> void:
	# Prevent messing with internal
	if not is_node_ready(): return
	
	if is_external_child(node): remove_external_child(node)
	
	queue_redraw()


func _on_child_order_changed() -> void:
	queue_redraw()
