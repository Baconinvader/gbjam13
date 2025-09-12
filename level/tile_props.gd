extends Resource

class_name TileProps

enum TileType {
	ANY = 0,
	FLOOR = 1,
	WALL = 2,
	AIR = 3,
	EDGE = 4
}

@export var name:String = "TILE"
@export var solid:bool = false
@export var tile_type:TileType = TileType.ANY
@export var colour:Color = Color.WHITE
@export var max_health:int = 0


@export var damage_model:DamageModel
