@tool
extends Resource
class_name RoomData

@export var data:Dictionary = {}
@export var entities:Array[EntityData] = []

var entity_names:Array[String]:
	get:
		var names:Array[String]
		for ent:EntityData in entities:
			names.append(ent.name)
		return names

var entity_dict:Dictionary[String,EntityData]:
	get:
		var dict:Dictionary[String,EntityData] = {}
		for ent:EntityData in entities:
			dict[ent.name] = ent
		return dict
