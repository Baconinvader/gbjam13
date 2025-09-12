extends Node2D

class_name DamageDecal

var damage_stages:Array[Texture2D] = []

# Tile to which this is attached to
var tile_pos:Vector2i:set=_set_tile_pos
func _set_tile_pos(val:Vector2i):
	tile_pos = val
	position = g.room.pos_from_tile(tile_pos)
	
	
var tile_data:TileData = null:get=_get_tile_data
func _get_tile_data() -> TileData:
	if tile_pos == Vector2i(-1,-1):
		return null
	return g.room.tiles.get_cell_tile_data(tile_pos)

var per_tile_data:PerTileData:get=_get_per_tile_data
func _get_per_tile_data() -> PerTileData:
	return g.room.get_per_tile_data(tile_pos)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Generate if not set
	if damage_stages.is_empty():
		for i in range(1,5):
			var stage_tex:Texture2D = ResourceLoader.load("res://res/gfx/effects/rock_damage%s.tres" % i)
			damage_stages.append(stage_tex)

func update_stage():
	var health:float = per_tile_data.health# tile_data.get_custom_data("health")
	var max_health:float = per_tile_data.max_health# tile_data.get_custom_data("max_health")
	var damage_frac:float = 1.0 - (health/max_health)
	
	var stage:int = roundi(damage_frac*(damage_stages.size()-1) )
	var stage_tex:Texture2D = damage_stages[stage]
	$sprite.texture = stage_tex
	
func _exit_tree() -> void:
	# So the decal is no longer references
	tile_data = null
