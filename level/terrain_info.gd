extends Object

class_name TerrainInfo

## Tileset
var tileset:TileSet:set=_set_tileset
func _set_tileset(val:TileSet):
	coords_list.clear()
	tileset = val
	if not tileset:
		return
		
	# Get ID
	terrain_id = -1
	for ti:int in tileset.get_terrains_count(terrain_set_id):
		var check_name:String = tileset.get_terrain_name(0, ti)
		if check_name == terrain_name:
			terrain_id = ti
	if terrain_id == -1:
		var err_str:String = "Failed to find Terrain \"%s\" in TileSet %s" % [terrain_name, tileset]
		if Engine.is_editor_hint(): print(err_str)
		else: Err.err(err_str)

	# Get all tiles with peeking bits containing terrain ID
	for index:int in tileset.get_source_count():
		# Source index
		var sid:int = tileset.get_source_id(index)
		
		var ts:TileSetAtlasSource = tileset.get_source(sid)
		for ti:int in ts.get_tiles_count():
			var tile_atlas_coords:Vector2i = ts.get_tile_id(ti)
			var tile_data:TileData = ts.get_tile_data(tile_atlas_coords, 0)
			
			# If tile contains peeking bit with this terrain, assume it is part
			# of the terrain (basically assuming no blending)
			var tile_in_terrain:bool = false
			if tile_data.terrain_set == terrain_set_id and tile_data.terrain == terrain_id:
				tile_in_terrain = true
				
			if not tile_in_terrain:
				for cni:int in range(0,16):
					if not tile_data.is_valid_terrain_peering_bit(cni):
						continue
						
					var peeking_bit:int = tile_data.get_terrain_peering_bit(cni)
					if peeking_bit == terrain_id:
						tile_in_terrain = true
						break
					
			# Check for all peering bits to set default
			if default_coords == Vector2i(-1,-1):
				var all_peering_bits:bool = true
				var any_peering_bits:bool = false
				if tile_in_terrain:
					if not (tile_data.terrain_set == terrain_set_id and tile_data.terrain == terrain_id):
						all_peering_bits = false
					if all_peering_bits:
						for cni:int in range(0,16):
							if not tile_data.is_valid_terrain_peering_bit(cni):
								continue
							var peeking_bit:int = tile_data.get_terrain_peering_bit(cni)
							any_peering_bits = true
							if peeking_bit != terrain_id:
								all_peering_bits = false
								break
					if all_peering_bits and any_peering_bits:
						default_coords = tile_atlas_coords

					
			if tile_in_terrain:
				coords_list.append(tile_atlas_coords)
				update_tile_data(sid, tile_atlas_coords)
				
		# If unable to find default coords, check for ONLY middle peering bit to set default
		if default_coords == Vector2i(-1,-1):
			for tile_atlas_coords:Vector2i in coords_list:
				var tile_data:TileData = ts.get_tile_data(tile_atlas_coords, 0)
				
				var no_peering_bits:bool = true
				for cni:int in range(0,16):
					if not tile_data.is_valid_terrain_peering_bit(cni):
						continue
					var peeking_bit:int = tile_data.get_terrain_peering_bit(cni)
					if peeking_bit == terrain_id:
						no_peering_bits = false
						break
				if no_peering_bits:
					default_coords = tile_atlas_coords

## Layer this Terrain uses (FLOOR, WALL, AIR) (is this used?)
var tile_layer:TileProps.TileType = TileProps.TileType.WALL

				
			
## Terrain properties
var props:TileProps
## Terrain Set, assumed 0
var terrain_set_id:int = 0
## Name of the Terrain within the Terrain Set
var terrain_name:StringName
## ID of Terrain within Terrain Set, set by tileset
var terrain_id:int = -1
## Use for checking/setting, best to just set a single tile
## Set automatically if not set manually
var default_coords:Vector2i = Vector2i(-1,-1)
## All TileSet coords that contain a tile in this set
var coords_list:Array[Vector2i] = []

func _init(terrain_tileset:TileSet=null, name:StringName="", default_atlas_coords:Vector2i=Vector2i(-1,-1),
terrain_props:TileProps=null, layer:TileProps.TileType=TileProps.TileType.WALL) -> void:
	terrain_name = name
	default_coords = default_atlas_coords
	props = terrain_props
	tileset = terrain_tileset
	tile_layer = layer
	

## Whether or not specified tile atlas coords are part of this terrain
func has_coords(atlas_coords:Vector2i) -> bool:
	if atlas_coords in coords_list:
		return true
	else:
		return false
		
## Update tile atlas coords TerrainInfo, TileProps
func update_tile_data(source:int, coords:Vector2i) -> bool:
		var atlas_source:TileSetAtlasSource = tileset.get_source(source)
		if not has_coords(coords):
			return false
			
		var td:TileData = atlas_source.get_tile_data(coords, 0)
		if td:
			td.set_custom_data("terrain_info", self)
			if props:
				td.set_custom_data("props",props)
			else:
				td.set_custom_data("props",null)
		else:
			return false

		return true
	

## Utility function for setting up TerrainInfos
## No side effects, so can be called via Editor (e.g. for RoomPresetRandomBox)
static func make_terrain_info_from_name(terrain_name:String, props_name:String, tileset:TileSet=null, tile_type:TileProps.TileType=TileProps.TileType.ANY) -> TerrainInfo:
	
	if not tileset:
		tileset = load("res://res/gfx/ss_tiles.tres")
	
	var props:TileProps = load("res://level/props/%s.tres" % props_name)
	
	if tile_type == TileProps.TileType.ANY:
		tile_type = props.tile_type

	var new_terrain:TerrainInfo = TerrainInfo.new(tileset, terrain_name, Vector2i(-1,-1), props, tile_type)
	
	return new_terrain
