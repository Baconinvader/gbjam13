extends Node

class_name GearSlot

## Different types of Gear that can be equipped,
## keep somewhat synced with Item.Category
enum GearType {
	HEAD = 4,
	BODY = 5,
	TOOL_PRIMARY = 6,
	TOOL_SECONDARY = 7,
	CONSUMABLE = 8
}

## Type of gear that can be equipped to this slot
@export var gear_type:GearType = GearType.CONSUMABLE

## Creature that uses this specific GearSlot
@export var creature:Creature = null

## Actual equipped item
var item:Item = null:set=_set_item
func _set_item(val:Item):
	var old_val:Item = item
	if item:
		item.gear_slot = null
		item.details_changed.disconnect(_on_item_details_changed)
	
	item = val
	if item:
		item.gear_slot = self
		item.details_changed.connect(_on_item_details_changed)
	
	item_set.emit(old_val)

## Emitted whenever item set
signal item_set(old_item:Item)

## Emitted whenever item details changed
signal item_details_changed()

func _on_item_details_changed():
	item_details_changed.emit()
