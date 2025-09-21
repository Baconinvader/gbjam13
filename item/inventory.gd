extends Node

class_name Inventory

## Called whenever an item value in the inventory changes
signal contents_changed(item:Item, amount:int)

## Called whenever the selected Item changes
signal selected_changed(old_selected:Item)

## List of items
## For now, assume that Item objects with amount x0
@export var items:Array[Item] = []
## If set, maximum number of items that can be stored in items list
## If not set, no limit on items
@export var max_items:int = 12
@onready var items_node:Node = $items

## Entity this Inventory is part of, if any
@export var entity:Entity:get=_get_entity,set=_set_entity
## Used for overriding
var _entity:Entity = null
func _get_entity() -> Entity:
	if _entity:
		return _entity
	# Attempt to get automatically
	var parent_node:Node = get_parent()
	while parent_node and not parent_node is Entity:
		parent_node = parent_node.get_parent()
	if parent_node:
		return parent_node
	return null



## Currently selected Item, if any
var selected_item:Item = null:get=_get_selected_item,set=_set_selected_item
## Used to prevent infinite recursion on setter/getter
var _selected_item:Item = null
func _get_selected_item() -> Item:
	if not _selected_item:
		return null
	if not _selected_item in items:
		# Modify item since it doesn't exist in inventory any more
		_selected_item = null
		return null
	return _selected_item

func _set_selected_item(val:Item):
	var old_val:Item = selected_item
	_selected_item = val
	if val != old_val:
		selected_changed.emit(old_val)
## Index of the currently selected Item
## Set to -1 by default (represents no selected item)
var selected_index:int = -1:get=_get_selected_index,set=_set_selected_index
func _get_selected_index() -> int:
	if not selected_item:
		return -1
	return items.find(selected_item)
func _set_selected_index(val:int):
	if val == -1:
		selected_item = null
		return
	#if val >
	selected_item = items[val]
		
func _set_entity(val:Entity):
	_entity = val

## Get a item name String for each Item in this Inventory
func get_item_names() -> Array[String]:
	var item_names:Array[String] = []
	for item:Item in items:
		for i in item.amount:
			item_names.append(item.item_name)
	return item_names

## Clear all Items in this Inventory and load from names
func set_from_item_names(item_names:Array[String]):
	clear()
	for item_name:String in item_names:
		try_add_item_data(item_name, 1)

## Returns Item in this inventory from an item name
## Returns null if none exist
func item_from_name(item_name:StringName) -> Item:
	for item:Item in items:
		if item.item_name == item_name:
			return item
			
	return null

## Returns the amount of the named Item in the Inventory
## Returns 0 if no item is found with the name
func amount_from_name(item_name:StringName) -> int:
	var item:Item = item_from_name(item_name)
	if not item:
		return 0
	return item.amount

## Use instead of direct access for signals, etc
func change_amount(item_name:String, amount):
	var item:Item = item_from_name(item_name)
	if not item:
		Err.err("Cannot find Item \"%s\" in Inventory %s " % [item_name,self] )
		return null
	
	item.change_amount(amount)
	

func _on_item_amount_changed(item:Item, amount:int):
	contents_changed.emit(item, amount)

## Remove item from inventory
## Returns whether removal was successful
func remove_item(item:Item) -> bool:
	if not items_node.get_node_or_null(NodePath(item.name)):
		return false
	
	item.inventory = null
	item.amount_changed.disconnect(_on_item_amount_changed)
	item.queue_free()
	items.erase(item)
	return true
	
## Remove named item from inventory
## Returns whether removal was successful
func remove_named_item(item_name:String) -> bool:
	var item:Item = item_from_name(item_name)
	if not item:
		return false
		
	return remove_item(item)

## Clear the inventory
func clear():
	var nodes_to_remove:Array[Node] = $items.get_children()
	for node:Node in nodes_to_remove:
		var item_node := node as Item
		if item_node:
			item_node.change_amount(-item_node.amount)
			
			# Removed as item deleted automatically on amount == 0
			#remove_item(item_node)

	#items.clear()
	#pass
	

## Whether or not an item can be added to this inventory
## If full set, only returns true if the full amount can be added
func can_add_item(item:Item, full:bool=false) -> bool:
	var existing_item:Item = item_from_name(item.item_name)
	# No item, so we can add if there are free slots
	if not existing_item:
		if not item.ignore_full_inventory and max_items and items.size() == max_items:
			return false 
			
		if item.can_add_to(self):
			return true
		else:
			return false
		
	# Check if we go over stack size
	var new_amount:int = existing_item.amount + item.amount
	if full:
		if new_amount < 0 or new_amount > existing_item.max_amount:
			return false
	else:
		if existing_item.amount == existing_item.max_amount:
			return false
	
	return true
	
## Add an item to this inventory
## If an existing Item is found, the original is freed
## If delete_only_if_fully_added is set, then the item is only added if the full amount can be added
func add_item(item:Item, delete_only_if_fully_added:bool=false):
	item.on_add_to(self)
	if not item.add_to_inventory:
		return
	
	var existing_item:Item = item_from_name(item.item_name)
	
	if existing_item:
		var can_add_full:bool = can_add_item(item, true)
		
		var old_amount:int = existing_item.amount
		existing_item.change_amount(item.amount)
		var change:int = existing_item.amount-old_amount
		if not delete_only_if_fully_added or can_add_full:
			item.queue_free()
			
		contents_changed.emit(existing_item, change)
	else:
		items.append(item)
		item.inventory = self
		item.amount_changed.connect(_on_item_amount_changed)
		if item.get_parent():
			item.reparent(items_node)
		else:
			items_node.add_child(item)
		contents_changed.emit(item, item.amount)
		
	# TODO make this smaller
	#Effect.make_text_effect("+%dx %s" % [item.amount, item.pretty_name], G.PaletteColour.PURPLE, Vector2.ZERO, g.player, Vector2(0,-12), 0.5*item.amount )
	
## Add an item to this inventory, if possible
## Returns whether or not addition was successful
func try_add_item(item:Item) -> bool:
	item.on_try_add_to(self)
	if can_add_item(item):
		add_item(item)
		return true
	else:
		return false
		
## Add an item made from data to this inventory, if possible
## Returns whether or not addition was successful
func try_add_item_data(item_name:String, amount:int) -> bool:
	var item:Item = Item.from_data(item_name, amount)
	return try_add_item(item)

func _ready():
	pass

## Select the previous item in the Inventory
## If only_usable set, the next USABLE Item will be selected
func select_previous(only_usable:bool=false):
	# Set default
	var new_index:int
	if selected_index == -1:
		if not items:
			Err.err("Inventory %s attempted to select previous item, but items list was empty" % self)
			return
		new_index = items.size()
	else:
		new_index = selected_index
		
	var items_checked:int = 0
	var valid_index:bool = false
	while not valid_index:
		new_index -= 1
		# Wrap back
		if new_index == -1:
			new_index = items.size()-1
			
		var sel_item:Item = items[new_index]
		items_checked += 1
		# Failed to find valid item in inventory to select
		valid_index = true
		if only_usable and not sel_item.usable:
			valid_index = false
		
		if items_checked == items.size():
			break
		
	if valid_index:
		selected_index = new_index
	else:
		# No usable items
		#Err.err("Unable to find valid previous index for Inventory %s" % self)
		selected_index = -1
	
## Select the next item in the Inventory
## If only_usable set, the next USABLE Item will be selected
func select_next(only_usable:bool=false):
	# Set default
	var new_index:int
	if selected_index == -1:
		if not items:
			Err.err("Inventory %s attempted to select next item, but items list was empty" % self)
			return
		new_index= -1
	else:
		new_index = selected_index
	
	var items_checked:int = 0
	var valid_index:bool = false
	while not valid_index:
		new_index += 1
		# Wrap back
		if new_index == items.size():
			new_index = 0
			
		var sel_item:Item = items[new_index]
		items_checked += 1
		# Failed to find valid item in inventory to select
		valid_index = true
		if only_usable and not sel_item.usable:
			valid_index = false
		
		if items_checked == items.size():
			break
		
	if valid_index:
		selected_index = new_index
	else:
		# No usable items
		#Err.err("Unable to find valid next index for Inventory %s" % self)
		selected_index = -1
		
## Save this Inventory to a Resource
func save_data() -> InventoryData:
	var dat:InventoryData = InventoryData.new()

	dat.max_items = max_items
	dat.item_names = get_item_names()
	dat.selected_index = selected_index
	
	return dat
	
## Load this Inventory's data from a Resource
func load_data(dat:InventoryData):
	max_items = dat.max_items
	set_from_item_names(dat.item_names)
	selected_index = dat.selected_index
		
