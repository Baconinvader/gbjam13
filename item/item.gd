extends Node

class_name Item

const ITEM_BASE_PATH:String = "res://item/"

enum Category {
	MISC = 0,
	EQUIPPABLE = 1,
	CONSUMABLE = 2,
}
	

@export_category("Info")
## Item name
@export var item_name:String
## Display name
var pretty_name:String:get=_get_pretty_name
func _get_pretty_name() -> String:
	return item_name.capitalize()

## The category this Item is part of, mainly used for player inventories
@export var item_category:Category = Category.CONSUMABLE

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

@export var usable:bool = false


## if actual Item usage time ends up being too low
## If set to < 0.0, ignored
@export var min_use_time:float = 0.25

## Default text to use when showing use info
@export var default_use_string:String = "Use Item"
## Default amount of item to consume per use
@export var consume_amount:int = 1


@export_category("Effects")
## If set, name of the Effect frames to spawn when using this item
@export var use_effect_name:String = "use_item_generic"
## If set, name of the Effect frames to spawn when ending use of this item
@export var use_ended_effect_name:String = ""
## If set, name of the Effect frames to spawn the cancelling use of this Item
@export var use_cancelled_effect_name:String = ""

## Time of use/end/cancel Effects
@export var effect_time:float = -1.0
## Start offset of use/end/cancel Effects
@export var effect_start_offset:Vector2 = -Vector2(0.0, 0.0)
## End offset of use/end/cancel Effects
@export var effect_end_offset:Vector2 = -Vector2(0.0, g.TH*0.5)
## Start colour of use/end/cancel Effects
@export var effect_colour_start:Color = Color.WHITE
## End colour of use/end/cancel Effects
@export var effect_colour_end:Color = Color(1.0, 1.0, 1.0, 0.5)

@export_category("Sounds")
## If set, name of the sound to play when using this item
@export var use_sound_name:String = "item_use_started"
## If set, name of the sound to play when ending use of this item
@export var use_ended_sound_name:String = ""
## If set, name of the sound to play when cancelling use of this Item
@export var use_cancelled_sound_name:String = "item_use_cancelled"

## Last Entity to use this Item. Set automatically on use()
var last_user:Entity = null


## Minimum time taken to use this Item,

## Emitted when item use BEGINS
signal used(item:Item)
## Emitted when item use ENDS
signal use_ended(item:Item, user:Creature)
## Whether or not this Item's use has been cancelled
var use_is_cancelled:bool = false:set=_set_use_is_cancelled
func _set_use_is_cancelled(val:bool):
	if val and not use_is_cancelled:
		use_is_cancelled = true
			
		use_cancelled.emit(self, last_user)
		if use_cancelled_effect_name:
			# Custom cancel effect
			make_use_effect(use_cancelled_effect_name, last_user, false)
			play_use_sound(use_cancelled_sound_name)
		else:
			# Reverse of use effect
			make_use_effect(use_effect_name, last_user, true)
			play_use_sound(use_cancelled_sound_name)
	else:
		use_is_cancelled = val
	
## Emitted if item use CANCELLED
signal use_cancelled(item:Item, user:Creature)



@export_category("Equip")

## Entity which has this item equipped
## Set using equip()/unequip()
var equipper:Creature = null
signal equipped(item:Item, user:Creature)
signal unequipped(item:Item, user:Creature)
var is_equipped:bool:get=_get_is_equipped
func _get_is_equipped() -> bool:
	if equipper:
		return true
	else:
		return false
## Whether this item can be equipped
## If set, make sure usable is also set
@export var equippable:bool = false


## If not set, Item will not actually be added to Inventory item list
## when add_item called. Used for situations where you only want side effects
## E.g health pickups
@export var add_to_inventory:bool = true

## Inventory used for this item, if any
var inventory:Inventory = null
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
		
		#Err.trace("Item %s %d -> %d (%d)" % [item_name, old_amount, amount, new_amount])
		
		# Remove from Inventory if none left
		if not amount and inventory:
			inventory.remove_item(self)
		return false
	else:
		amount = new_amount
		amount_changed.emit(self, amount-old_amount)
		
		#Err.trace("Item %s %d -> %d (%d)" % [item_name, old_amount, amount, new_amount])
		
		# Remove from Inventory if none left
		if not amount and inventory:
			inventory.remove_item(self)
		return true
		

## Converts an Item class name to it's scene path
static func name_to_path(item_name:String, suffix:String="") -> String:
	var path_name:String
	if item_name.is_absolute_path():
		path_name = item_name
	else:
		path_name = ITEM_BASE_PATH
		path_name += item_name.to_snake_case()+"%s.tscn" % suffix
	return path_name

## Create Item object from name and amount
static func from_data(item_name:String, amount:int) -> Item:
	var scene_path:String = name_to_path(item_name)
	if not ResourceLoader.exists(scene_path):
		scene_path = name_to_path(item_name, "_item")
		if not ResourceLoader.exists(scene_path):
			Err.err("Cannot find Item class with name \"%s\"" % item_name)
			return null
		
	var item_node:Item = load(scene_path).instantiate()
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
	
## Whether or not the item can be used
## Override as required (especially if overriding consume)
func can_use(user:Entity) -> bool:
	if not usable:
		return false
	if amount - consume_amount < 0:
		return false
	if equippable:
		var user_creature := user as Creature
		if not user_creature or not can_equip(user_creature):
			return false
	return true
	
## Use string of item, defaults to just default_use_string
## Override as required
func get_use_string() -> String:
	return default_use_string
	
## Use the item
func use(user:Entity):
	use_is_cancelled = false
	last_user = user
		
	make_use_effect(use_effect_name, user)
	play_use_sound(use_sound_name)
		
	on_use(user)
	used.emit(self)
	
## Play a sound for item use/cancellation
func play_use_sound(sound_name:String):
	if not sound_name:
		return
	Sound.play(sound_name)
	
## Make an Effect for item use/cancellation
## If reverse set, effect is done with animation reversed and parameters switched
func make_use_effect(effect_name:String, user:Entity, reverse:bool=false):
	if not effect_name:
		return
		
		
	var pos:Vector2
	var start_offset:Vector2
	var end_offset:Vector2
	
	if reverse:
		if effect_start_offset == effect_end_offset:
			pos = effect_end_offset
			start_offset = Vector2.ZERO
			end_offset = Vector2.ZERO
		else:
			pos = Vector2.ZERO
			start_offset = effect_end_offset
			end_offset = effect_start_offset
	else:
		if effect_start_offset == effect_end_offset:
			pos = effect_start_offset
			start_offset = Vector2.ZERO
			end_offset = Vector2.ZERO
		else:
			pos = Vector2.ZERO
			start_offset = effect_start_offset
			end_offset = effect_end_offset
		

	Effect.make_detailed_effect(effect_name, -Vector2(0.0, g.TH*0.5), user, effect_time,
	start_offset, end_offset, effect_colour_start, effect_colour_end, reverse)
	

## Called when Item used
## SHOULD override (prefer overriding this over use)
func on_use(user:Entity):
	end_use(user)
	
## Call this when the item is finished being used (e.g. all effects done)
## NOT called automatically (unless on_use not overridden)
func end_use(user:Entity):
	use_ended.emit(self, user)
	if not use_is_cancelled:
		make_use_effect(use_ended_effect_name, user)
		play_use_sound(use_ended_sound_name)
		consume(user)
	
		
## Whether or not the item can be used
## Override as required 
func can_equip(user:Creature) -> bool:
	if not equippable:
		return false
	#if equipper:
	#	return false
	return true
	
## Equip the item
func equip(user:Creature):
	equipper = user
	if equipper.equipped_item and equipper.equipped_item != self:
		equipper.equipped_item.unequip()
	
	# Calling thsi before equipped_item incase g.use_item_on_equip is set
	on_equip(user)
	equipper.equipped_item = self
	
	
	equipped.emit(self, user)
	
## Unequip the item
func unequip():
	if not equipper:
		Err.warn("Tried to unequip item, but it had no equipper")
		return
	var old_equipper:Creature = equipper
	on_unequip(equipper)
	
	equipper = null
	old_equipper.equipped_item = null
	
	
	unequipped.emit(self, old_equipper)
	
## Called when Item equipped
## SHOULD override (prefer overriding this over equip)
func on_equip(user:Creature):
	pass

## Called when Item unequipped
## SHOULD override (prefer overriding this over unequip)
func on_unequip(user:Creature):
	pass
	
func _notification(what:int):
	if not equippable:
		return
	if (what == NOTIFICATION_PREDELETE):
		if equipper:
			unequip()
