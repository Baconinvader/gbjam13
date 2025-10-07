extends Node2D

class_name Room

const DEBUG:bool = true
const DEBUG_CONNECTION_COLOUR:Color = Color(1.0, 0.0, 0.0, 0.5)

## Set in _ready
var room_name:String = ""
## If set, overrides room_name which is typically set via Scene
@export var room_name_override:String = ""

## If set, music to play when Room entered
@export var music_name:String = "ambient1"

## Set by Level
var level:Level = null

## Set by RoomSetup
var room_setup:RoomSetup = null

@export var tileset:TileSet

@onready var tiles_floor:TileMapLayer = $tiles/tiles_floor
@onready var tiles_edge:TileMapLayer = $tiles/tiles_edge
@onready var tiles:TileMapLayer = $tiles/tiles
@onready var tiles_air:TileMapLayer = $tiles/tiles_air
@onready var tile_layers:Dictionary = {
	TileProps.TileType.FLOOR:tiles_floor,
	TileProps.TileType.EDGE:tiles_edge,
	TileProps.TileType.WALL:tiles,
	TileProps.TileType.AIR:tiles_air
}


@onready var entities_node:Node2D = %entities
@onready var decals:Node2D = %decals
@onready var effects:Node2D = %effects
@onready var misc_node:Node2D = %misc

@onready var move_room_up_trigger:Trigger = %move_room_up
@onready var move_room_down_trigger:Trigger = %move_room_down
@onready var move_room_left_trigger:Trigger = %move_room_left
@onready var move_room_right_trigger:Trigger = %move_room_right

#46
## If set != -1, seed set for the Room's random number generator
@export var rng_seed:int = -1:set=_set_rng_seed #42
func _set_rng_seed(val:int):
	rng_seed = val
	if rng_seed == -1:
		if rng:
			rng.free()
	else:
		if not rng:
			rng = RandomNumberGenerator.new()
			rng.seed = rng_seed
	
## If rng_seed != -1, random number generator used for this Room
var rng:RandomNumberGenerator = null

var player_spawn_pos:Vector2:
	get:
		var marker:Marker2D = get_node_or_null("%player_spawn_marker")
		if not marker:
			return Vector2(3,3)*g.TS
		else:
			return marker.position
## Get all Entity objects in room
var entities:Array[Entity]:get=_get_entities
func _get_entities() -> Array[Entity]:
	var ent_list:Array[Entity] = []
	# Assume correct typing
	ent_list.assign(entities_node.get_children())
	return ent_list
		

var connections:Dictionary[Vector2i,Room] = {
	Vector2i.UP:null,
	Vector2i.DOWN:null,
	Vector2i.LEFT:null,
	Vector2i.RIGHT:null
}:set=_set_connections
func _set_connections(val:Dictionary[Vector2i,Room]):
	connections = val

## Emitted when this Room becomes current because the Player moved to it from another room
signal moved_to(from_dir:Vector2i)

var enabled:bool:set=_set_enabled
func _set_enabled(val:bool):
	var old_val:bool = enabled
	enabled = val
	if enabled:
		process_mode = Node.PROCESS_MODE_INHERIT
		visible = true
		position = Vector2.ZERO
		
		if not old_val:
			update_music()
	else:
		process_mode = Node.PROCESS_MODE_DISABLED
		visible = false
		position = Vector2(1000, 1000)
		
	enabled_set.emit()
		
## Emitted whenever enabled value set
signal enabled_set()
		
## Play the music for this room, if any
func update_music():
	if music_name:
		if Sound.current_music_name != music_name:
			Sound.play_music(music_name)
	else:
		Sound.stop_music()

### SETUP
## Actual number of tiles in horizontal direction
var tiles_width:int

## Actual number of tiles in vertical direction
var tiles_height:int

## Emitted when end() called
signal ended(room:Room)

## Emitted when a tile is about to be destroyed
signal tile_destroying(old_per_tile_layer_data:PerTileLayerData)

## Emitted when the per tile data for a tile position is set
signal per_tile_data_set(old_per_tile_data:PerTileData,
new_per_tile_data:PerTileData)

		
## Per-Tile info
## Each key should be a Vector2i, each value a PerTileData
var per_tile_data_dict:Dictionary = {}
## Prefer these over direct getter and setter
func get_per_tile_data(pos:Vector2i) -> PerTileData:
	if pos in per_tile_data_dict:
		return per_tile_data_dict[pos]
	else:
		return null
func get_per_tile_layer_data(pos:Vector2i, layer:TileProps.TileType) -> PerTileLayerData:
	var per_tile_data:PerTileData = get_per_tile_data(pos)
	return per_tile_data.layers[layer]
	
## List of PerTileData objects that contain layers which receive update_XXX calls
## Handled by PerTileData
var per_tile_update_list:Array[PerTileData] = []
		
func set_per_tile_data(pos:Vector2i, val:PerTileData):
	# Remove existing
	var existing_data:PerTileData = get_per_tile_data(pos)
	per_tile_data_set.emit(existing_data, val)
	if existing_data:
		# Transfer entities list over
		val.entities = existing_data.entities
		existing_data.free()
	per_tile_data_dict[pos] = val
	val.update_cache()
	


## Basically get_used_rect for union of every layer
var tile_rect:Rect2i:get=_get_tile_rect
func _get_tile_rect() -> Rect2i:
	# For debugger
	if not is_node_ready():
		return Rect2i(0,0,0,0)
	var floor_rect:Rect2i = tiles_floor.get_used_rect()
	var wall_rect:Rect2i = tiles.get_used_rect()
	var air_rect:Rect2i = tiles_air.get_used_rect()
	
	var w:int = maxi(maxi(floor_rect.size.x, wall_rect.size.x), air_rect.size.x)
	var h:int = maxi(maxi(floor_rect.size.y, wall_rect.size.y), air_rect.size.y)
	
	return Rect2i(0,0,w,h)

## Basically local_to_map
## TODO replace this/Enity.tile_pos with since /g.TS?
func tile_pos(pos:Vector2) -> Vector2i:
	# Done since this can occur before ready
	
	var tp:Vector2i = $tiles/tiles.local_to_map(pos)
	return tp
	
## Basically map_to_local
func pos_from_tile(tp:Vector2i, center:bool=false) -> Vector2:
	var pos:Vector2 = tiles.map_to_local(tp)
	if center:
		pass
		#pos += Vector2(g.TW*0.5, g.TH*0.5)
	return pos
	

	
## Add the player to one of the spawns
func spawn_player(spawn_tp:Vector2i = Vector2i(-1.0,1.0) ):
	add_entity(g.player)

	if spawn_tp == Vector2i(-1.0,-1.0):
		spawn_tp = Vector2i(4,4)
			

	g.player.tile_pos = spawn_tp

## TODO fix
## Generate this room's tiles, add it to the tree and set it up
func start():
	g.main.game.add_child(self)
	g.mode = g.GameMode.GAME

## Called when no longer g.room
func end(_clear:bool=false):
	ended.emit(self)
	g.main.take_player()

	
## For a set of atlas coords, get the associated TerrainInfo, if there is one
func get_terrain_info_of_atlas(atlas_coords:Vector2i) -> TerrainInfo:
	var terrain:TerrainInfo = null
	for terrain_info:TerrainInfo in g.terrain_info_list:
		if terrain_info.has_coords(atlas_coords):
			terrain = terrain_info
			break
			
	return terrain
	

func set_tile_atlas_coords(pos:Vector2i, atlas_coords:Vector2i, tile_layer:TileProps.TileType):
	if tile_layer == TileProps.TileType.ANY:
		Err.err("Invalid layer var (%d) for set_tile_atlas_coords, defaulting to %d" % [tile_layer, TileProps.TileType.WALL])
		tile_layer = TileProps.TileType.WALL
	var layer:TileMapLayer = tile_layers[tile_layer]
	layer.set_cell(pos, g.default_tile_source, atlas_coords)

## Set single tile
## If modify edges set, EDGE layer also set
func set_tile(pos:Vector2i, coords:Vector2i, layer_override:TileProps.TileType=TileProps.TileType.ANY, modify_edges:bool=true):
	var terrain:TerrainInfo = get_terrain_info_of_atlas(coords)

	var tile_map_layer:TileMapLayer
	if layer_override != TileProps.TileType.ANY:
		tile_map_layer = tile_layers[layer_override]
	
			
	if terrain:
		if layer_override == TileProps.TileType.ANY:
			tile_map_layer = tile_layers[terrain.tile_layer]
		layer_override = terrain.tile_layer
		
		#var surrounding_tiles:Array[Vector2i] = tile_map_layer.get_surrounding_cells(pos)
		#surrounding_tiles = [
		#	pos+Vector2i(-1,-1),
		#	pos+Vector2i(0,-1),
		#	pos+Vector2i(1,-1),
		#	pos+Vector2i(-1,0),
		#	pos+Vector2i(1,0),
		#	pos+Vector2i(-1,1),
		#	pos+Vector2i(0,1),
		#	pos+Vector2i(1,1),
		#]
		
		if layer_override == TileProps.TileType.EDGE:
			tile_map_layer.set_cells_terrain_connect([pos], 0, terrain.terrain_id)
		
		#for surrounding_pos:Vector2i in surrounding_tiles:
		#	var atlas_coords:Vector2i = tile_map_layer.get_cell_atlas_coords(surrounding_pos)
	else:
		pass
		#set_tile_atlas_coords(pos, coords, layer_override)
		
	if layer_override == TileProps.TileType.WALL:
		var is_solid:bool = false
		var data:TileData = null
		if coords != Vector2i(-1,-1):
			# Check if wall solid, if so, delete floor
			# Bit of a hack
			
			
			data = g.default_atlas_source.get_tile_data(coords, 0)
			if data.get_collision_polygons_count(0) > 0:
				is_solid = true
				
			
			#else:
			#	var tile_props:TileProps = data.get_custom_data("props")
			#	if (tile_props and tile_props.solid):
			#		is_solid = true
			
			
			if is_solid:
				set_tile_atlas_coords(pos, Vector2i(-1,-1), TileProps.TileType.AIR)
		
		if modify_edges:

			var new_atlas_coords:Vector2i = tile_map_layer.get_cell_atlas_coords(pos)

			var edge_atlas_coords:Vector2i
			if new_atlas_coords != g.empty_atlas_coords and data and data.terrain != -1:
				edge_atlas_coords = g.empty_atlas_coords
			else:
				edge_atlas_coords = g.terrain_info_dict["terrain_edge"].default_coords

			set_tile(pos, edge_atlas_coords, TileProps.TileType.EDGE, false)
			return

	var per_tile_data:PerTileData = PerTileData.new(self, pos)
	set_per_tile_data(pos,per_tile_data)

	
#func generate_room(rect:Rect2i, floor_coords:Vector2i, wall_coords:Vector2i):
#	for x:int in range(rect.position.x, rect.position.x+rect.size.x):
#		for y:int in range(rect.position.y, rect.position.y+rect.size.y):
#			var pos:Vector2i = Vector2i(x,y)
#			set_tile(pos, empty_atlas_coords)
			
# Fill a rectangle in one of the layers with a given tile
func fill_rect(rect:Rect2i, atlas_coords:Vector2i, tile_layer:TileProps.TileType=TileProps.TileType.ANY):
	for x:int in range(rect.position.x, rect.position.x+rect.size.x):
		for y:int in range(rect.position.y, rect.position.y+rect.size.y):
			var pos:Vector2i = Vector2i(x,y)
			set_tile(pos, atlas_coords, tile_layer)
				
# Set all tiles to their max healths
func reset_health(tile_map:TileMapLayer):
	for coords:Vector2i in tile_map.get_used_cells():
		#var tile_data:TileData = tile_map.get_cell_tile_data(coords)
		var per_tile_data:PerTileData = get_per_tile_data(coords)
		if per_tile_data and per_tile_data.wall:
			per_tile_data.health = per_tile_data.max_health

			



## Add an Entity to the correct layer on the Room
## If do_set_tile_pos set, Entity tile pos is set to set_pos
func add_entity(entity:Entity, do_set_tile_pos:bool=false, set_pos:Vector2i=Vector2i.ZERO):
	if entity is Creature:
		entity.doing_movement = false
		entity.ending_movement = false
	
	var old_emit_tile_changed_on_room_set:bool
	if do_set_tile_pos:
		old_emit_tile_changed_on_room_set = entity.emit_tile_changed_on_room_set
		entity.emit_tile_changed_on_room_set = false
		
	var old_entity_room:Room = entity.room

	if entity.get_parent():
		if entity.get_parent() != entities_node:
			entity.owner = null
			entity.reparent(entities_node)
	else:
		entities_node.add_child(entity)
		
	if do_set_tile_pos:
		entity.tile_pos = set_pos
	
	entity.added_to_room.emit(old_entity_room)

	if do_set_tile_pos:
		entity._on_entity_tile_changed(set_pos)
		entity.emit_tile_changed_on_room_set = old_emit_tile_changed_on_room_set
		
	entity.update_room()
			
## Is a single tile available for setting
func is_tile_free(pos:Vector2i) -> bool:
	var wall_tile_data:PerTileLayerData = get_per_tile_layer_data(pos, TileProps.TileType.WALL)
	if wall_tile_data.props:
		return false
			
	return true
		
# Is a rect of tiles available for settings
func are_tiles_free(rect:Rect2) -> bool:
	for x:int in range(rect.position.x, rect.position.x+rect.size.x):
		for y:int in range(rect.position.y, rect.position.y+rect.size.y):
			if not is_tile_free(Vector2i(x,y)):
				return false
	return true
	
# Create background tiles outside of the room
func generate_background(width:int, height:int):
	var room_rect:Rect2i = Rect2i(0,0,width,height)
	for x:int in range(0, width):
		for y:int in range(0, height):
			var pos:Vector2i = Vector2i(x,y)
			if room_rect.has_point(pos):
				continue
				
			
			set_tile(pos, g.default_border_terrain.default_coords)
	
## Generate an initial empty layout
func generate_empty(bounds:Rect2i):
	for x:int in range(bounds.position.x, bounds.end.x):
		for y:int in range(bounds.position.y, bounds.end.y):
			var pos:Vector2i = Vector2i(x,y)
			set_tile(pos, g.default_wall_terrain.default_coords, TileProps.TileType.WALL, false)
			set_tile(pos, g.empty_atlas_coords, TileProps.TileType.EDGE, false)
			
			# TODO maybe make this so floor tiles start off empty and become populated as tile
			# destruction occurs?
			set_tile(pos, g.default_path_terrain.default_coords, TileProps.TileType.FLOOR)
			
			set_tile(pos, g.empty_atlas_coords, TileProps.TileType.AIR)
	

func update_connections():
	var new_connections:Dictionary[Vector2i,Room] = {}
	for dir:Vector2i in room_setup.connections:
		var con_setup:RoomSetup = room_setup.connections[dir]
		if not con_setup:
			continue
			
		var con_room:Room = con_setup.room_instance
		new_connections[dir] = con_room
	
	connections = new_connections
	update_debug()

func _ready() -> void:
	g.reset.connect(_on_reset)
	
	if room_name_override:
		room_name = room_name_override
	else:
		var fp:String = scene_file_path# get_tree().current_scene.scene_file_path
		var r_name:String = fp.rsplit("/",false,1)[-1].split(".",false,1)[0]
		room_name = r_name.capitalize()
		
	if not tileset:
		tileset = tiles.tile_set
		
	tiles_width = 0
	tiles_height = 0
	
	for tk:TileProps.TileType in tile_layers.keys():
		var tl:TileMapLayer = tile_layers[tk]
		tiles_width = maxi(tiles_width, tl.get_used_rect().size.x)
		tiles_height = maxi(tiles_height, tl.get_used_rect().size.y)

	if not Vector2i(0,-1) in connections:
		move_room_up_trigger.queue_free()
		move_room_up_trigger = null
	if not Vector2i(0,1) in connections:
		move_room_down_trigger.queue_free()
		move_room_down_trigger = null
	if not Vector2i(-1,0) in connections:
		move_room_left_trigger.queue_free()
		move_room_left_trigger = null
	if not Vector2i(1,0) in connections:
		move_room_right_trigger.queue_free()
		move_room_right_trigger = null
		
	# Set PTD
	setup_per_tile_data()
	update_debug()
	
	# Setup Entities
	for ent:Entity in entities:
		ent.added_to_room.emit(null)

## Create all the PerTileData objects for this room
func setup_per_tile_data():
	#set_tile(pos:Vector2i, coords:Vector2i
	for x:int in tiles_width:
		for y:int in tiles_height:
			var tp:Vector2i = Vector2i(x,y)
			var existing_atlas_coords:Vector2i = tiles.get_cell_atlas_coords(tp)
			set_tile(tp, existing_atlas_coords, TileProps.TileType.WALL, true)

	
func _on_reset():
	if g.room == self:
		end()
	


# Get the entity if there is one at a given tile position
## Can also provide a list of Entities to ignore
## TODO use segments to make work with covering_tiles
func get_entity_at(tp:Vector2i, ignore:Array[Entity]=[], solid_only:bool=false) -> Entity:
	###Prof.prof_start("get_entity_at")
	#var seg:LevelSegments.Segment = segments_node.get_segment_for_tile_pos_ng(tp)
	# get_tree().get_nodes_in_group("entities")
	var ptd:PerTileData = get_per_tile_data(tp)
	for entity:Entity in ptd.entities:
		if entity in ignore or (solid_only and not entity.solid):
			continue
			
		#if entity.current_tile_pos == tp:
		# ###Prof.prof_end("get_entity_at")
		#	return entity
				
		#for covering_tile:Vector2i in entity.covering_tiles:
		#	if covering_tile == tp:
		#		###Prof.prof_end("get_entity_at")
		#		return entity

		###Prof.prof_end("get_entity_at")
		return entity
	###Prof.prof_end("get_entity_at")
	return null

## Check whether a given position is within the Room
func is_in_bounds(tp:Vector2i) -> bool:
	return tiles_floor.get_used_rect().has_point(tp)

## Get the tile data, if there is any, at a given tile position
func get_tile_data_at(tp:Vector2i, layer:TileProps.TileType) -> TileData:
	var tile_data:TileData = tile_layers[layer].get_cell_tile_data(tp)
	return tile_data
	

func get_tile_props(tp:Vector2i, layer_tile_type:TileProps.TileType) -> TileProps:
	
	var tile_data:TileData = tile_layers[layer_tile_type].get_cell_tile_data(tp)
	if not tile_data:
		return null
		
	var tile_props:TileProps = tile_data.get_custom_data("props")
	if not tile_props:
		return null
		
	return tile_props
	
## Get if a tile is destructable
func is_destructable_at(tp:Vector2i, layer:TileProps.TileType=TileProps.TileType.WALL) -> bool:
	var tile_props:TileProps = get_tile_props(tp, layer)
	if not tile_props:
		return false
		
	var max_health:float = tile_props.max_health
	if max_health:
		return true
	return false


## Damage a tile and all entities on it
## returns if tile health was dropped to or below 0
func damage_tile_and_entities(coords:Vector2i, amount:float, source:Object=null, layer=TileProps.TileType.WALL) -> bool:
	var ptd:PerTileData = get_per_tile_data(coords)
	var old_pickup:Pickup = null
	if ptd:
		old_pickup = ptd.pickup
		for tile_ent:Entity in ptd.entities:
			tile_ent.do_damage(amount, source)
			
	var res = damage_tile(coords, amount, layer, source)
	
	if res and is_instance_valid(old_pickup):
		if old_pickup.destroy_on_wall_tile_destroyed:
			old_pickup.destroy()
		else:
			# TODO improve
			var new_ptd:PerTileData = get_per_tile_data(coords)
			new_ptd.pickup = old_pickup
		
	return res
	
## Damage a tile, returns if health was dropped to or below 0
func damage_tile(coords:Vector2i, amount:float, layer=TileProps.TileType.WALL, source:Object=null) -> bool:
	var per_tile_layer_data:PerTileLayerData = get_per_tile_layer_data(coords, layer)
	if not per_tile_layer_data:
		return false
		
	var max_health:float = per_tile_layer_data.max_health
	var health:float = per_tile_layer_data.health
	if not max_health:
		return false
		
	if per_tile_layer_data:
		var damage_model:DamageModel = per_tile_layer_data.props.damage_model
		if damage_model:
			amount = damage_model.modify_damage(amount, source)
			
	if not is_zero_approx(amount):
			
		health = clamp(health - amount, 0, max_health)
	
		per_tile_layer_data.health = health
		
		var damage_decal:DamageDecal = per_tile_layer_data.damage_decal
		if damage_decal:
			if health == max_health:
				damage_decal.queue_free()
		else:
			# Create decal
			if health > 0 and health < max_health:
				damage_decal = per_tile_layer_data.make_damage_decal()
				
				
		per_tile_layer_data.update_damage_decal()
		
			
	if health <= 0:
		var tile_atlas_coords:Vector2i = tile_layers[layer].get_cell_atlas_coords(coords)
		destroy_tile(coords, layer)
		return true
	else:
		return false
	
## Destroy a tile and any Entities on the tile
func destroy_tile_and_entities(coords:Vector2i, layer=TileProps.TileType.WALL):
	var per_tile_data:PerTileData = get_per_tile_data(coords)
	for entity in per_tile_data.entities:
		entity.destroy()
		
	destroy_tile(coords, layer)
		
## Destroy a tile
func destroy_tile(coords:Vector2i, layer=TileProps.TileType.WALL):
	var per_tile_layer_data:PerTileLayerData = get_per_tile_layer_data(coords, layer)
	
	tile_destroying.emit(per_tile_layer_data)
	
	var damage_decal:DamageDecal = per_tile_layer_data.damage_decal
	if damage_decal:
		damage_decal.queue_free()
	set_tile(coords, g.empty_atlas_coords, layer)
	
	Effect.make_effect("rock_destroy", pos_from_tile(coords))
	
	
## Get a list of properties that will be saved/loaded.
## Override as required
func get_save_props() -> Array[String]:
	return [
		"room_name"
	]
	
	
## Save this Room to a Resource
func save_data() -> RoomData:
	var dat:RoomData = RoomData.new()
	for prop:String in get_save_props():
		var val = get(prop)
		dat.data[prop] = val
		
	for ent:Entity in entities:
		if ent.is_queued_for_deletion():
			continue
		var ent_dat:EntityData = ent.save_data()
		if not ent_dat: # Some Entities do not save
			continue
		dat.entities.append(ent_dat)
		
	return dat
	
## Load this Entity's data from a Resource
func load_data(dat:RoomData):
	for prop:String in dat.data:
		var val = dat.data[prop]
		set(prop, val)
		
	var ent_list:Array[Entity] = entities
	# Ensure all non-loaded Entities are removed
	var keep_entities:Dictionary[String, bool]
	for ent:Entity in ent_list:
		keep_entities[ent.name] = false
		
	# Array of new Entities we will need to create
	var new_entities:Array[EntityData] = []
	for ent_dat:EntityData in dat.entities:
		if not ent_dat.name in keep_entities:
			new_entities.append(ent_dat)
		else:
			keep_entities[ent_dat.name] = true
			
	var ent_dat_dict:Dictionary[String, EntityData] = dat.entity_dict
	# Remove/modify existing Entities
	for ent_name:String in keep_entities:
		var do_keep:bool = keep_entities[ent_name]
		var ent:Entity = entities_node.get_node(ent_name)
		if not do_keep:
			ent.queue_free()
			#print("FREEING ENTITY: ", ent_name)
			continue
			
		var old_tp:Vector2i = ent.current_tile_pos
		ent.load_data(ent_dat_dict[ent_name])
		ent.load_data_ready(ent_dat_dict[ent_name])
		#print("MODDING ENTITY: ", ent_name, old_tp," -> ", ent.tile_pos)
		
	# Create new Entities
	for new_ent_dat:EntityData in new_entities:
		var new_ent:Entity
		if new_ent_dat.add_to_room:
			new_ent = Entity.from_data(new_ent_dat)
			
			add_entity(new_ent, true, new_ent_dat.tile_pos)
			new_ent.load_data_ready(new_ent_dat)
			
			#print("ADDING ENTITY: ", new_ent_dat.name)
			
func update_debug():
	%debug_text.text = "%s" % self
	
func _to_string() -> String:
	var s:String = "-INV_ROOM-"
	if is_instance_valid(self):
		s = room_name
		
		var con_str:String = ""
		if connections.get(Vector2i.UP): con_str += "U"
		if connections.get(Vector2i.DOWN): con_str += "D"
		if connections.get(Vector2i.LEFT): con_str += "L"
		if connections.get(Vector2i.RIGHT): con_str += "R"
		s += "[%s]" % con_str
		
	return s
	

func _on_moved_to(from_dir:Vector2i):

	var new_player_pos:Vector2i = Vector2i(-1,-1)
	match from_dir:
		Vector2i.UP:
			new_player_pos = Vector2i(g.player.tile_pos.x, tiles_height-1)
		Vector2i.DOWN:
			new_player_pos = Vector2i(g.player.tile_pos.x, 0)
		Vector2i.LEFT:
			new_player_pos = Vector2i(tiles_width-1, g.player.tile_pos.y)
		Vector2i.RIGHT:
			new_player_pos = Vector2i(0, g.player.tile_pos.y)
			
		Vector2i.ZERO:
			# For doors, etc
			pass
		_:
			Err.warn("Invalid dir for Room._on_moved_to: %s" % from_dir)
			new_player_pos = Vector2i(2,2)

	add_entity(g.player, bool(new_player_pos != Vector2i(-1,-1)), new_player_pos)
	
## Change room to one of the connected rooms
func move_to_connection(dir:Vector2i):
	if dir != Vector2i.ZERO and not dir in connections:
		Err.err("%s not found in Room %s" % [dir, self])
		return
		
	var new_room:Room = connections[dir]
	level.room = new_room
	
	new_room.moved_to.emit(dir)

func _on_move_room_up_triggered(_trigger: Trigger, _triggerer: Entity, _first_trigger: bool, _first_turn_trigger: bool) -> void:
	move_to_connection(Vector2i(0,-1))
func _on_move_room_down_triggered(_trigger: Trigger, _triggerer: Entity, _first_trigger: bool, _first_turn_trigger: bool) -> void:
	move_to_connection(Vector2i(0,1))
func _on_move_room_left_triggered(_trigger: Trigger, _triggerer: Entity, _first_trigger: bool, _first_turn_trigger: bool) -> void:
	move_to_connection(Vector2i(-1,0))
func _on_move_room_right_triggered(_trigger: Trigger, _triggerer: Entity, _first_trigger: bool, _first_turn_trigger: bool) -> void:
	move_to_connection(Vector2i(1,0))


func _draw() -> void:
	return
	#var draw_cons = {
	#	Vector2i.UP:[Vector2i(0,0), Vector2i(tiles_width-1,1) ],
	#	Vector2i.DOWN:[Vector2i(0,tiles_height-2), Vector2i(tiles_width-1,1) ],
		
	#	Vector2i.LEFT:[Vector2i(0,0), Vector2i(1,tiles_height-1) ],
	#	Vector2i.RIGHT:[Vector2i(tiles_width-2,0), Vector2i(1,tiles_height-1) ]
	#}
	
	#for con:Vector2i in draw_cons:
	#	if not con in connections:
	#		continue
		
	#	var p1_t:Vector2i = draw_cons[con][0]
	#	var p2_t:Vector2i = draw_cons[con][1]
	#	var p1:Vector2 = pos_from_tile(p1_t, false)
	#	var p2:Vector2 = p2_t*g.TS_I
		
	#	draw_rect(Rect2(p1, p2), DEBUG_CONNECTION_COLOUR)
		
