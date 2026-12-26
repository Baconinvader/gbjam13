extends Node

class_name Item

const ITEM_BASE_PATH:String = "res://item/items/"

## Item categories,
## keep somewhat synced with GearSlot.GearType
enum Category {
	MISC = 0,
	
	HEAD = 4,
	BODY = 5,
	TOOL_PRIMARY = 6,
	TOOL_SECONDARY = 7,
	CONSUMABLE = 8
}

var pretty_item_category:get=_get_pretty_category
func _get_pretty_category() -> String:
	match item_category:
		Category.TOOL_PRIMARY:
			return "Weapon"
		Category.TOOL_SECONDARY:
			return "Weapon"
	return "%s" % Category.find_key(item_category).to_lower().capitalize()
	

@export_category("Info")

## Name of Item
@export var item_name:String:get=_get_item_name,set=_set_item_name
func _get_item_name() -> String:
	if _item_name_override:
		return _item_name_override
	var file_name:String = scene_file_path.get_file().trim_suffix(".tscn")
	var o_name:String = file_name.capitalize()
	return o_name
var _item_name_override:String = ""
func _set_item_name(val:String):
	_item_name_override = val


## Display name
var pretty_name:String:get=_get_pretty_name
func _get_pretty_name() -> String:
	return item_name.trim_suffix("Item").strip_edges()
	

## The category this Item is part of, mainly used for player inventories
@export var item_category:Category = Category.MISC

## Description of Item
@export_multiline var description:String = ""

## Item texture
@export var tex:Texture2D

@export_category("Inventory")
## Stack amount of this item
@export var amount:int = 1
signal amount_changed(item:Item, change:int)
## Maximum amount of this item that can be carried
@export var max_amount:int = 10
## If set, will be added to Inventory even when Inventory is full
@export var ignore_full_inventory:bool = false

@export_category("Use")

## Set in use(), unset in end_use()
var is_being_used:bool = false

## Whether this Item can be used in exploration
@export var usable:bool = false

## Whether this Item can be used manually in overworld
@export var world_usable:bool = false

## Default text to use when showing use info
@export var default_use_string:String = "Use Item"
## Default amount of item to consume per use
@export var consume_amount:int = 1

## If set, name of frames for Effect used when using Item
## For now, implemented on a per-item basis
@export var effect_frames_name:String = ""

## Time for this Item to do stuff (e.g. emit heat) before being consumed
@export var use_time:int = 0
var use_time_left:int = 0:set=_set_use_time_left
func _set_use_time_left(val:int):
	var old_val:int = use_time_left
	use_time_left = val
	use_time_left_set.emit(old_val)

## Emitted whenever use_time_left set
signal use_time_left_set(old_val:int)

@export_category("Stats")

## Used to melt IceBlockers
@export var melt_strength:int = 0

## Applied to equipper
@export var temperature:float = 0.0


@export_category("Sounds")
## If set, name of the sound to play when using this item
@export var use_sound_name:String = "item_use_started"
## If set, name of the sound to play when ending use of this item
@export var use_ended_sound_name:String = ""


## Last Entity to use this Item. Set automatically on use()
var last_user:Entity = null

## Whether this Item was last used inside a Room or outside
var last_used_in_world:bool = false


## Emitted when inventory changed
signal inventory_changed(item:Item, inventory:Inventory)

## Emitted when item use BEGINS
signal used(item:Item)
## Emitted when item use ENDS
signal use_ended(item:Item, user:Creature)

## Emit as required
signal details_changed()

@export_category("Equip")

## GearSlot this Item is connected to, if any.
## Don't set directly, set via GearSlot.item
var gear_slot:GearSlot = null:set=_set_gear_slot
func _set_gear_slot(val:GearSlot):
	var old_val:GearSlot = gear_slot
	gear_slot = val
	gear_slot_set.emit(old_val)
	
## Emitted whenever gear_slot set
signal gear_slot_set(old_val:GearSlot)
	
	
var equipper:Entity:
	get:
		if not gear_slot: return null
		return gear_slot.party_member

var is_equipped:bool:
	get: return true if gear_slot else false


## Inventory used for this item, if any
var inventory:Inventory = null:set=_set_inventory
func _set_inventory(val:Inventory):
	var old_val:Inventory = inventory
	inventory = val
	if old_val != val:
		if inventory and pickup_dlg_name:
			Stage.qccs(inventory.owner, "dialogue", {
				"dlg_name":pickup_dlg_name
			})

	inventory_changed.emit(self, inventory)

## Whether or not this item is the one selected in the Item's Inventory
var is_selected:bool:get=_get_is_selected
func _get_is_selected() -> bool:
	if not inventory:
		return false
	if inventory.selected_item == self:
		return true
	return false

## Use this instead of amount setter since it can return a bool
## Returns whether or not the full amount could be added/removed
func change_amount(change:int) -> bool:
	var old_amount:int = amount
	var new_amount:int = amount + change
	if new_amount < 0 or new_amount > max_amount:
		amount = clampi(new_amount, 0, max_amount)
		amount_changed.emit(self, amount-old_amount)
		details_changed.emit()
		
		#Err.trace("Item %s %d -> %d (%d)" % [item_name, old_amount, amount, new_amount])
		
		# Remove from Inventory if none left
		if not amount and inventory:
			inventory.remove_item(self)
		return false
	else:
		amount = new_amount
		amount_changed.emit(self, amount-old_amount)
		details_changed.emit()
		
		#Err.trace("Item %s %d -> %d (%d)" % [item_name, old_amount, amount, new_amount])
		
		# Remove from Inventory if none left
		if not amount and inventory:
			inventory.remove_item(self)
			
			if gear_slot:
				gear_slot.item = null
		return true
		

## Converts an Item class name to it's scene path,
## use g.node_from_name instead
static func name_to_path(item_name:String, suffix:String="") -> String:
	var path_name:String
	if item_name.is_absolute_path():
		path_name = item_name
	else:
		path_name = ITEM_BASE_PATH
		path_name += item_name.to_snake_case()+"%s.tscn" % suffix
	return path_name

## Connects item_names and their associated PackedScene,
## bit of a hack
static var item_scene_dict:Dictionary[String, PackedScene] = {}
static func setup_item_scene_dict(path:String=ITEM_BASE_PATH):
	var files: PackedStringArray = []


	var dir = DirAccess.open(path)
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		var file_path: String = (path + "/" + file_name).simplify_path()
		if dir.current_is_dir():
			if not file_name in [".godot", ".tmp"]:
				files.append_array(setup_item_scene_dict(file_path))
		elif file_name.get_extension() == "tscn":
			files.append(file_path)
		file_name = dir.get_next()

	if path == ITEM_BASE_PATH:
		# Actually set up item_scene_dict
		for file:String in files:
			var item_scene:PackedScene = load(file)
			var item = item_scene.instantiate()
			if not item is Item:
				if Err:
					Err.warn("Non-Item found in items path: %s" % file)
				else:
					printerr("WARNING: Non-Item found in items path: %s" % file)
				continue
			#var scene_file_name:String = file.get_file().trim_suffix(".tscn")
			item_scene_dict[item.item_name] = item_scene
	else:
		# Recursively return file paths
		return files
		
		
## Dialogue to display before Item picked up, if any (if flag exists and is set)
@export var flag_pre_pickup_dlg_name:String = ""
## Dialogue to display before Item picked up, if any (if not set or doesn't exist)
@export var no_flag_pre_pickup_dlg_name:String = ""
## If set, determines the flag that determines pickup dialogue
@export var pre_pickup_dlg_flag:String = ""

var pre_pickup_dlg_name:get=_get_pre_pickup_dlg_name
func _get_pre_pickup_dlg_name() -> String:
	if pre_pickup_dlg_flag and g.flags.get(pre_pickup_dlg_flag):
		return flag_pre_pickup_dlg_name
	else:
		return no_flag_pre_pickup_dlg_name
		
## Dialogue to display when Item picked up, if any (if flag exists and is set)
@export var flag_pickup_dlg_name:String = ""
## Dialogue to display when Item picked up, if any (if not set or doesn't exist)
@export var no_flag_pickup_dlg_name:String = ""

var pickup_dlg_name:get=_get_pickup_dlg_name
func _get_pickup_dlg_name() -> String:
	if pickup_dlg_flag and g.flags.get(pickup_dlg_flag):
		return flag_pickup_dlg_name
	else:
		return no_flag_pickup_dlg_name

## If set, determines the flag that determines pickup dialogue
@export var pickup_dlg_flag:String = ""
		
static func _static_init() -> void:
	setup_item_scene_dict()

## Create Item object from name and amount
static func from_data(item_name:String, amount:int) -> Item:
	# Bit of a hack
	if not item_name.ends_with("_item"): item_name += "_item"
	var item_node:Item
	
	var item_scene:PackedScene = item_scene_dict.get(item_name)
	if item_scene:
		item_node = item_scene.instantiate()
	else:
		item_node = g.node_from_name(item_name, g.NameType.ITEM)
	
	#var scene_path:String = name_to_path(item_name)
	#if not ResourceLoader.exists(scene_path):
	#	scene_path = name_to_path(item_name, "_item")
	#	if not ResourceLoader.exists(scene_path):
	#		Err.err("Cannot find Item class with name \"%s\"" % item_name)
	#		return null
		
	#var item_node:Item = load(scene_path).instantiate()
	item_node.amount = amount
	return item_node
	
func _to_string() -> String:
	if not is_instance_valid(self):
		return "-INV-"
		
	var s = "%sx%d/%d" % [item_name,amount,max_amount]
		
	return s
	
## Whether or not this Item can be added to an Inventory
## Note that this doesn't handle stack checking, that's done in Inventory
## Use for custom checks
func can_add_to(inventory:Inventory) -> bool:
	return true

## Called automatically when trying to add to Inventory
func on_try_add_to(inventory:Inventory):
	pass

## Called automatically when added to Inventory
func on_add_to(inventory:Inventory):
	pass
	
## Consume some of this item, e.g. when item used
## Does NOT call use
## Override as required, or modify consume_amount
func consume(_user:Entity):
	change_amount(-consume_amount)
	
## Whether or not the Item can be put into a GearSlot
func can_equip_to_slot(slot:GearSlot) -> bool:
	if int(item_category) != int(slot.gear_type): return false
	var owner:PartyMember = slot.party_member
	
	if is_equipped: return false

	return true
	

	
## Whether or not the Item can be used
func can_use(user:Entity) -> bool:
	if get_use_priority(user) < 0.0:
		return false
		
	# Prevent using while already being used
	if amount == 1 and is_being_used:
		return false
		
	# Prevent queuing the same item twice
	var full_stages:Array[Stage] = g.stage_manager.queued_new_stages
	full_stages.append_array(g.stage_manager.stage_list)
	if is_instance_valid(g.stage_manager.current_base_stage):
		full_stages.append_array([g.stage_manager.current_base_stage])
	
	for q_stage:Stage in full_stages:
		var q_use_stage := q_stage as UseItemStage
		if not q_use_stage: continue
		if q_use_stage.item == self:
			return false
		
	return true
	
## Used to determine which Item should be used by Creature,
## override as required (especially if overriding consume).
## Return < 0.0 for no use, 1.0 for default
func get_use_priority(user:Entity) -> float:
	if not usable:
		return -1.0
	if amount - consume_amount < 0:
		return -1.0
	return 1.0
	
## Use string of item, defaults to just default_use_string
## Override as required
func get_use_string() -> String:
	return default_use_string
	
## Called by signal in UseItemStage
func _on_use_stage_finished(stage:Stage):
	if use_time:
		## Avoid consuming on stage end
		pass
	else:
		end_use(stage.entity)
	#consume(stage.entity)
	
## Use the item
func use(user:Entity, stage:Stage):
	last_user = user
	if last_user.room:
		last_used_in_world = false
	else:
		last_used_in_world = true
		
	play_use_sound(use_sound_name)
		
	is_being_used = true
	use_time_left = use_time
	
	on_use(user, stage)
	used.emit(self)
	
## Play a sound for item use/cancellation
func play_use_sound(sound_name:String):
	if not sound_name:
		return
	Sound.play(sound_name)
	
	

## Called when Item used
## SHOULD override (prefer overriding this over use)
func on_use(user:Entity, stage:Stage):
	pass
	#end_use(user)
	
## Call this when the item is finished being used (e.g. all effects done)
## NOT called automatically (except via ItemUseStage)
func end_use(user:Entity):
	is_being_used = false
	use_ended.emit(self, user)
	play_use_sound(use_ended_sound_name)
	consume(user)
	
## Called via Room whenever the room is current Room and stages are set
## Override as required
func update_stages():
	if is_equipped: update_equipped_stages()

## Like update_stages, but only called if is_equipped == true
func update_equipped_stages():
	pass

## Called via Room whenever the room is world Room and stages are set
func update_world_stages():
	if use_time_left:
		use_time_left -= 1
		if not use_time_left:
			end_use(last_user)
			
	if is_equipped: update_equipped_world_stages()
	
## Like update_world_stages, but only called if is_equipped == true
func update_equipped_world_stages():
	pass
	
## Called via get_stages() on equipper, regardless of whether used or not
func get_stages() -> Array[Stage]:
	var stages:Array[Stage] = []
	if is_equipped:
		stages.append_array(get_equipped_stages())
	if is_being_used:
		stages.append_array(get_used_stages())
	
	return stages

## Called via get_stages(), if is_equipped == true
func get_equipped_stages() -> Array[Stage]:
	var stages:Array[Stage] = []
	return stages
	
## Called via get_stages(), if currently used (between use() and end_use())
func get_used_stages() -> Array[Stage]:
	var stages:Array[Stage] = []
	return stages
	
