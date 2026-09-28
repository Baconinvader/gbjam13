extends Object

class_name PerTileData

static var next_id:int = 0

## Unique ID for this tile
var id:int = 0

## The PerTileLayerData objects this PerTileData keeps track of
var layers:Dictionary = {
	TileProps.TileType.FLOOR:null,
	TileProps.TileType.WALL:null,
	TileProps.TileType.AIR:null
}


## Get all the layers that are non-null
var layers_list:Array[PerTileLayerData]:get=_get_layers_list
func _get_layers_list() -> Array[PerTileLayerData]:
	var l_list:Array[PerTileLayerData] = []
	for val:PerTileLayerData in layers.values():
		if not val:
			continue
		l_list.append(val)
	return l_list
var c_layers_list:Array[PerTileLayerData]
	
## All the layers that contain TileProps data
var layers_props_list:Array[PerTileLayerData]:get=_get_layers_props_list
func _get_layers_props_list() -> Array[PerTileLayerData]:
	var l_list:Array[PerTileLayerData] = []
	for val:PerTileLayerData in layers.values():
		if not val or not val.props:
			continue
		l_list.append(val)
	return l_list
var c_layers_props_list:Array[PerTileLayerData]
	
## Whether any of the layers are solid
## Returns the first solid layer, if any
var solid:PerTileLayerData:get=_get_solid
func _get_solid() -> PerTileLayerData:
	for layer:PerTileLayerData in layers_list:
		if layer.props and layer.props.solid:
			return layer
		if layer.tile_data and layer.tile_data.get_collision_polygons_count(0) > 0:
			return layer
	#for props_layer:PerTileLayerData in c_layers_props_list:
	#	if props_layer.props.solid:
	#		return props_layer
	return null
var c_solid_layer:PerTileLayerData = solid
	
## Whether this tile is not solid and has no solid entities on it
var has_space:bool:get=_get_has_space
func _get_has_space() -> bool:
	if solid:
		return false
	#for ent:Entity in room.entities:
	#	if ent.solid:
	#		if ent.current_tile_pos == self.tile_pos:
	#			return false
	#		if ent is Creature: # TODO optimise
	#			if tile_pos == ent.moving_tile_pos:
	#				return false
	for ent:Entity in entities:
		if ent.solid:
			return false
	
	return true

var floor:PerTileLayerData:get=_get_floor
func _get_floor() -> PerTileLayerData:
	return layers[TileProps.TileType.FLOOR]

var wall:PerTileLayerData:get=_get_wall
func _get_wall() -> PerTileLayerData:
	return layers[TileProps.TileType.WALL]

var air:PerTileLayerData:get=_get_air
func _get_air() -> PerTileLayerData:
	return layers[TileProps.TileType.AIR]

## Reference to props max_health of wall
var max_health:float:get=_get_max_health
func _get_max_health() -> float:
	if wall:
		return wall.max_health
	else:
		return 0.0
		
## Health of wall
var health:float:get=_get_health
func _get_health() -> float:
	if wall:
		return wall.health
	else:
		return 0.0
func _set_health(val:float):
	if wall:
		wall.health = val
	else:
		Err.err("No wall to set health for")
		
## TODO remove for data use?
var room:Room = null
var tile_pos:Vector2i = Vector2i(-1,-1)


## Pickup on this tile, if any
var pickup:Pickup = null

## Entities on this tile, prefer add_entity and remove_entity over direct modification
var entities:Array[Entity] = []
## First Entity on this tile, if any
var entity:Entity:get=_get_entity
func _get_entity() -> Entity:
	if entities.is_empty():
		return null
	return entities[0]
	

## Add an Entity to the entities list of this tile
func add_entity(ent:Entity):
	###Prof.prof_start("PerTileData_add_entity")
	var index:int =  entities.find(ent)
	if index != -1:
		Err.err("%s found in new entities list when moving (%s -> %s)" % [ent, ent.old_tile_pos, tile_pos])
	else:
		entities.append(ent)
	
	print("%s adding %s (%s)" % [self, ent, entities])
	###Prof.prof_end("PerTileData_add_entity")
	
## Remove an Entity from the entities list of this tile
func remove_entity(ent:Entity):
	###Prof.prof_start("PerTileData_remove_entity")
	var index:int = entities.find(ent)
	if index != -1:
		entities.pop_at(index)
	else:
		if not ent.loading:
			Err.err("%s not found in old entities list when moving (%s -> %s)" % [ent, ent.old_tile_pos, tile_pos])
	
	print("%s removing %s (%s)" % [self, ent, entities])
	###Prof.prof_end("PerTileData_remove_entity")
	
	
## Creatures on this tile
var creatures:Array[Creature]:get=_get_creatures
func _get_creatures() -> Array[Creature]:
	var creature_list:Array[Creature] = []
	for ent:Entity in entities:
		if ent is Creature:
			creature_list.append(ent)
	return creature_list
## First Creature on this tile, if any
var creature:Creature:get=_get_creature
func _get_creature() -> Creature:
	for ent:Entity in entities:
		if ent is Creature:
			return ent
	return null
	
const USED_ORDER:Array[TileProps.TileType] = [TileProps.TileType.WALL, TileProps.TileType.FLOOR, TileProps.TileType.AIR]
## Get the "first" (WALL, AIR, FLOOR) layer that is used, or null otherwise
var first_used_layer_data:PerTileLayerData:get=_get_first_used_layer_data
func _get_first_used_layer_data() -> PerTileLayerData:
	# Choose layer
	var per_tile_layer_data:PerTileLayerData = null
	for layer:TileProps.TileType in USED_ORDER:
		per_tile_layer_data = layers[layer]
		if per_tile_layer_data.c_used:
			return per_tile_layer_data
	return null

		
## Damage overlay for the wall, if any
var damage_decal:DamageDecal = null:get=_get_damage_decal
func _get_damage_decal() -> DamageDecal:
	if wall:
		return wall.damage_decal
	return null

		
## (Re)make damage decal for this tile
func make_damage_decal():
	if damage_decal:
		damage_decal.queue_free()
	damage_decal = load("res://level/damage_decal.tscn").instantiate()
	damage_decal.tile_pos = tile_pos
	g.room.decals.add_child(damage_decal)
	
## Update the damage stage for the tile damage decal
func update_damage_decal():
	if damage_decal:
		damage_decal.update_stage()

		
### CACHE STUFF
func update_cache():
	c_layers_list = layers_list
	
	c_layers_props_list = layers_props_list


	for layer:TileProps.TileType in layers:
		var per_tile_layer_data:PerTileLayerData = layers[layer]
		per_tile_layer_data.update_cache()
		
	c_solid_layer = solid
		
func _init(tile_room:Room=null, room_tile_pos:Vector2i=Vector2i.ZERO) -> void:
	room = tile_room
	tile_pos = room_tile_pos
	
	var floor_layer:PerTileLayerData = PerTileLayerData.new(self, TileProps.TileType.FLOOR)
	var wall_layer:PerTileLayerData = PerTileLayerData.new(self, TileProps.TileType.WALL)
	var air_layer:PerTileLayerData = PerTileLayerData.new(self, TileProps.TileType.AIR)
	
	layers[TileProps.TileType.FLOOR] = floor_layer
	layers[TileProps.TileType.WALL] = wall_layer
	layers[TileProps.TileType.AIR] = air_layer
	

	id = next_id
	next_id += 1

	
func _notification(what:int):
	if (what == NOTIFICATION_PREDELETE):
		for layer:TileProps.TileType in layers:
			var layer_data:PerTileLayerData = layers[layer]
			layer_data.free()
		
			
	#super()
	
## Get the PerTileLayerData objects that surround this PerTileLayerData
## If single set, only get a single surrounding tile at the given direction
func get_surrounding_tiles(adj:bool=true, diag:bool=false, single:Vector2i=Vector2i.ZERO) -> Array[PerTileData]:
	var surrounding_tile_pos:Array[Vector2i] = []
	var pos:Vector2i = tile_pos
	
	if single:
		surrounding_tile_pos.append(pos+single)
	else:
		if adj:
			surrounding_tile_pos.append_array([
				pos+Vector2i(-1,0),
				pos+Vector2i(1,0),
				pos+Vector2i(0,-1),
				pos+Vector2i(0,1)
			])
			
		if diag:
			surrounding_tile_pos.append_array([
				pos+Vector2i(-1,-1),
				pos+Vector2i(1,-1),
				pos+Vector2i(-1,1),
				pos+Vector2i(1,1),
			])
	
	var ptd_list:Array[PerTileData] = []
	var ptd:PerTileData = null
	for s_pos:Vector2i in surrounding_tile_pos:
		ptd = room.per_tile_data_dict.get(s_pos, null)
		if not ptd:
			continue
			
		if single:
			return [ptd]
		ptd_list.append(ptd)
			
	return ptd_list
	
## Chance this tile can be set on fire
## Sum of burn_chance on all the layer TileProps
var burn_chance:float:get=_get_burn_chance
func _get_burn_chance() -> float:
	var sum_chance:float = 0.0
	for layer:PerTileLayerData in layers.values():
		if not layer or not layer.props:
			continue
		sum_chance += layer.props.burn_chance
	return sum_chance
			
## Can an Entity pass over this tile?
## Based on entity ground_mode
## If ignore_other_entities set, only the tile props are considered
func can_entity_pass(ent:Entity, ignore_other_entities:bool=false):
	if solid:
		return false
				
	if not ignore_other_entities:
		if not has_space:
			if entities[0] != ent:
				return false
			if entities.size() > 1:
				for i:int in range(1, entities.size()):
					if entities[i].solid:
						return false
				
	return true

func _to_string() -> String:
	if not is_instance_valid(self):
		return "-INV-"
	
	return "PTD_%s%s" % [id, tile_pos]
