@tool
extends Resource
class_name EntityData

@export var data:Dictionary = {}
@export var custom_data:Dictionary = {}
@export var scene_path:String
@export var tile_pos:Vector2i
## If set, Entity added to room during load
## Unset this for Entities like Player
@export var add_to_room:bool = true
var name:String:
	get: return data["name"]
