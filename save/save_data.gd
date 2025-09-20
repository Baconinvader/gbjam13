@tool
extends Resource
class_name SaveData

@export var level_data:LevelData
@export var player_data:EntityData
@export var flags:Dictionary[String,Variant] = {}

## Get readable info about the SaveData
@export var info:String = ""
