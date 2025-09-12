extends Node

class_name Card

@export var card_name:String = "Blank Card"

@export var base_use_cost:int = 1

var use_cost:get=_get_use_cost
func _get_use_cost() -> int:
	return base_use_cost
	
