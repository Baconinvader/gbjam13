@tool
extends Resource
class_name SaveData

@export var level_data:LevelData
@export var player_data:EntityData
@export var flags:Dictionary[String,Variant] = {}
