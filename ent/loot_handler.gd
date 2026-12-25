extends Entity

class_name LootHandler

## Weighted spawns for loot spawning
@export var loot_chances:Dictionary[String, float] = {}:
	set(val):
		loot_chances = val
		update_component()

## Amount to spawn for each Item (defaults to 1)
@export var amounts:Dictionary[String, int] = {}:
	set(val):
		amounts= val
		update_component()

## Minimum number of items that can be found
@export var min_items:int = 1:
	set(val):
		min_items = val
		update_component()

## Maximum number of items that can be found
@export var max_items:int = 3:
	set(val):
		max_items = val
		update_component()

## Guaranteed Items
@export var sure_items:Dictionary[String, int] = {}:
	set(val):
		sure_items = val
		update_component()

## If != -1, seed to use for RNG
@export var rng_seed_override:int = -1:
	set(val):
		rng_seed_override = val
		update_component()
		
## If set, overrides default "The party searches" text
@export var search_text:String = "":
	set(val):
		search_text = val
		update_component()


var loot_gen_count:int:
	set(val): %loot_handler_component.loot_gen_count = val
	get: return %loot_handler_component.loot_gen_count

func update_component():
	if not is_node_ready(): return
	%loot_handler_component.update_from_loot_handler(self)

		
func _ready() -> void:
	update_component()
		
## Return a randomly selected Array of names,amounts
func get_loot() -> Array[Array]:
	return %loot_handler_component.get_loot()
	
## Return the "sure" items of this LootHandler
func get_sure_loot() -> Array[Array]:
	return %loot_handler_component.get_sure_loot()
		

func get_stages() -> Array[Stage]:
	var stages:Array[Stage] = super()
	
	if loot_chances.is_empty() and sure_items.is_empty(): return stages
	if loot_gen_count: return stages
	if room.enemies: return stages
	

	var component_stages:Array[Stage] = %loot_handler_component.get_stages()
	stages.append_array(component_stages)
	
	return stages
