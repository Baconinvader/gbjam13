extends Object

class_name PerTileLayerData

static var next_id:int = 0

## Unique ID for this tile
var id:int = 0
## Health for this tile
var health:float = 0.0

## The layer enum value this PerTileLayerData is for
var layer:TileProps.TileType:get=_get_layer
func _get_layer() -> TileProps.TileType:
	if not per_tile_data:
		return TileProps.TileType.ANY
	return per_tile_data.layers.find_key(self)

## Reference to the TileProps the TileData the tile uses
var props:TileProps:set=_set_props
func _set_props(val:TileProps):
	props = val
	if props:
		health = props.max_health
	else:
		health = 0
	


## Reference to props max_health
var max_health:float:get=_get_max_health
func _get_max_health() -> float:
	if props:
		return props.max_health
	else:
		return 0.0
		
## Reference to props name
var name:String:get=_get_name
func _get_name() -> String:
	if props:
		return props.name
	else:
		return ""

var room:Room:get=_get_room
func _get_room() -> Room:
	if not per_tile_data:
		return null
	return per_tile_data.room
		
var tile_pos:Vector2i:get=_get_tile_pos
func _get_tile_pos() -> Vector2i:
	if not per_tile_data:
		return Vector2i(-1,-1)
	return per_tile_data.tile_pos

### TILEMAP DATA
### TODO cache
	
## The room tile map that is used by this specific layer
var tile_map:TileMapLayer:get=_get_tile_map_layer
func _get_tile_map_layer() -> TileMapLayer:
	return room.tile_layers[layer]

## The TileData object used for the specific tile on the TileMapLayer this
## PerTileLayerData is using
var tile_data:TileData:get=_get_tile_data
func _get_tile_data() -> TileData:
	return tile_map.get_cell_tile_data(tile_pos)

## Not very efficient, should improve (e.g. no PerTileLayerData)
## Whether this specific tile is actually used on the TileMapLayer
var used:bool:get=_get_used
func _get_used() -> bool:
	if atlas_coords != g.empty_atlas_coords:
		return true
	return false

## The atlas coords used for the specific tile on the TileMapLayer this
## PerTileLayerData is using
var atlas_coords:Vector2i:get=_get_atlas_coords
func _get_atlas_coords() -> Vector2i:
	if not tile_map:
		return Vector2i(-1,-1)
	return tile_map.get_cell_atlas_coords(tile_pos)
	
## The TerrainInfo used for the specific tile on the TileMapLayer this
## PerTileLayerData is using (member of custom data)
var terrain_info:TerrainInfo:get=_get_terrain_info
func _get_terrain_info() -> TerrainInfo:
	if not tile_data:
		return null
	return tile_data.get_custom_data("terrain_info")
	
### CACHE STUFF
## Number of times the cache has been updated
var c_cache_set:int = 0

var c_layer:TileProps.TileType
var c_props:TileProps
var c_room:Room
var c_tile_pos:Vector2i
var c_tile_map:TileMapLayer
var c_tile_data:TileData
var c_used:bool
var c_atlas_coords:Vector2i
var c_terrain_info:TerrainInfo

func update_cache():
	c_cache_set += 1
	c_layer = layer
	c_props = props
	c_room = room
	c_tile_pos = tile_pos
	c_tile_map = tile_map
	c_tile_data = tile_data
	c_used = used
	c_atlas_coords = atlas_coords
	c_terrain_info = terrain_info

	
## The TileProps used for the specific tile on the TileMapLayer this
## PerTileLayerData is using (member of custom data)
#var props:TileProps:get=_get_props
#func _get_props() -> TileProps:
#	return tile_data.get_custom_data("props")
	
var per_tile_data:PerTileData = null
		
## Damage overlay for this tile
var damage_decal:DamageDecal = null


		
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
		
func _init(per_tile_data=null, layer_tile_type:TileProps.TileType=TileProps.TileType.ANY) -> void:
	self.per_tile_data = per_tile_data
	layer = layer_tile_type
	props = room.get_tile_props(tile_pos, layer_tile_type)
	
	id = next_id
	next_id += 1
	
func _notification(what:int):
	if (what == NOTIFICATION_PREDELETE):
		if damage_decal:
			damage_decal.queue_free()
			damage_decal = null
		
