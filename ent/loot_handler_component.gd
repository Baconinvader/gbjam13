extends Node

class_name LootHandlerComponent

## Weighted spawns for loot spawning
@export var loot_chances:Dictionary[String, float] = {
	
}
## Set in _ready
var loot_name_list:Array[String] = []
var loot_chance_list:Array[float] = []

## Amount to spawn for each Item (defaults to 1)
@export var amounts:Dictionary[String, int] = {
	
}

## Minimum number of items that can be found
@export var min_items:int = 1

## Maximum number of items that can be found
@export var max_items:int = 3

## Guaranteed Items
@export var sure_items:Dictionary[String, int] = {
	
}

## If != -1, seed to use for RNG
@export var rng_seed_override:int = -1

## If set, overrides default "The party searches" text
@export var search_text:String = ""

var rng:RandomNumberGenerator

## Number of times looting has occured
var loot_gen_count:int = 0


func _ready() -> void:
	rng = RandomNumberGenerator.new()
	if rng_seed_override != -1:
		rng.seed = rng_seed_override
	update_loot_chances()
	
## Set values from parent LootHandler
func update_from_loot_handler(handler:LootHandler):
	for prop_name:String in ["loot_chances", "amounts", "min_items", "max_items",
	"sure_items", "rng_seed_override", "search_text"]:
		set(prop_name, handler.get(prop_name) )
	
	if rng_seed_override != -1:
		rng.seed = rng_seed_override
		
	update_loot_chances()
	
func update_loot_chances():
	loot_chance_list.clear()
	loot_name_list.clear()
	for k:String in loot_chances.keys():
		var v:float = loot_chances[k]
		loot_name_list.append(k)
		loot_chance_list.append(v)
		
## Return a randomly selected Array of names,amounts
func get_loot() -> Array[Array]:
	var items:Array[Array] = []
	
	var amount:int = rng.randi_range(min_items, max_items)
	if loot_chance_list.is_empty(): return items
	for i:int in amount:
		var item_i:int = rng.rand_weighted(loot_chance_list)
		
		var item_name:String = loot_name_list[item_i]
		var item_amount:int = amounts.get(item_name, 1)
		var item_data:Array = [item_name, item_amount]
		items.append(item_data)
		
	
	return items
	
## Return the "sure" items of this LootHandler
func get_sure_loot() -> Array[Array]:
	var items:Array[Array] = []
	
	for item_name:String in sure_items:
		var item_amount:int = sure_items[item_name]
		var item_data:Array = [item_name, item_amount]
		items.append(item_data)
		
	
	return items
		
func get_stages() -> Array[Stage]:
	var stages:Array[Stage] = []

	loot_gen_count += 1

	var loot_stage:SearchStage = Stage.ms("search", {"loot_handler":self, "search_text":search_text})
	stages.append(loot_stage)
	
	loot_stage.cancelled.connect(_on_loot_stage_cancelled)
	
	return stages

func _on_loot_stage_cancelled(_stage:Stage):
	loot_gen_count -= 1
