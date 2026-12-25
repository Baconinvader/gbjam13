extends Control

class_name InventoryItemView

## Expected size for $icon, used to calculate scale of icon gfx
const DEFAULT_ICON_SIZE:int = 32.0


# Amount of the item since last check
var old_amount:int = -1:set=_set_old_amount
func _set_old_amount(val:int):
	old_amount = val

@export var tex:Texture2D:set=_set_tex
func _set_tex(val:Texture2D):
	tex = val
	$icon.texture = tex
## If set, tex set to item tex
@export var use_item_tex:bool = true

## If set, text rises up whenever amount changes
@export var show_val_change_effect:bool = true

## If set and in an InventoryView,
## amount text offset uses this InventoryItemView's amount_text_offset property
@export var do_override_amount_text_offset:bool = false
## Amount to offset the "amount" label from the end of the "item_name" label rect
@export var amount_text_offset:int = 16

## If set, amount text x will be based on select button x - offset instead of name x + offset
@export var apply_amount_text_offset_from_end:bool = true

## The InventoryView that this is a achild of, if any
## Set via InventoryView
var parent_inventory_view:InventoryView

## Item to monitor
#@export var item_name:StringName = "":set=_set_item_name
#func _set_item_name(val:StringName):	
#	var old_item_name:StringName = item_name
#	item_name = val
#	if old_item_name or not dummy_item:
#		if dummy_item:
#			dummy_item.free()
			
#		if item_name:
#			dummy_item = Item.from_data(item_name, 0)
#			if dummy_item == null:
#				Err.err("No item found for view with item_name \"%s\" " % item_name)
#			add_child(dummy_item)
#		else:
#			dummy_item = null
			
#	update_item_inventory_only()
	
#	update_info()
	
## If set, max amount of the item is shown along with amount
@export var show_max_amount:bool = false

## If set, select button is shown as separate object
@export var show_select_button:bool = true

@export var can_select:bool = true:set=_set_can_select
func _set_can_select(val:bool):
	var old_val:bool = can_select
	can_select = val
	can_select_set.emit(old_val)
	if old_val != can_select:
		update_select_button_node()
## Emitted whenever can_select set
signal can_select_set(old_val:bool)

## Whether or not to show use button
@export var show_use_button:bool = false:set=_set_show_use_button
func _set_show_use_button(val:bool):
	var old_val:bool = show_use_button
	show_use_button = val
	if old_val != val:
		update_use_button_node()

## the index into the InventoryItemView children of this object's parent
var view_index:int:get=_get_view_index
func _get_view_index() -> int:
	if not item:
		return -1
		
	var parent_node = get_parent()
	if not parent_node:
		return -1
	var view:InventoryItemView
	var i:int = 0
	for node:Node in get_parent().get_children():
		view = node as InventoryItemView
		if view and is_instance_valid(view) and not view.is_queued_for_deletion() and is_instance_valid(view.item) and view.item.usable:
			if view == self:
				break
			i += 1
	return i
	


var item:Item:get=_get_item,set=_set_item
func _get_item() -> Item:
	return item_inventory_only
func _set_item(val:Item):
	item_inventory_only = val
	
var item_name:String:
	get: return item.item_name if item else ""
	
var inventory:Inventory = null:set=_set_inventory
func _set_inventory(val:Inventory):
	var inventory_creature:Creature = null
	if inventory:
		inventory.contents_changed.disconnect(_on_inventory_contents_changed)
		inventory.selected_changed.disconnect(_on_inventory_selected_changed)
		
		inventory_creature = inventory.entity as Creature
		if inventory_creature:
			inventory_creature.equipped_item_changed.disconnect(_on_inventory_creature_equipped_item_changed)

	inventory = val
	if inventory:
		inventory.contents_changed.connect(_on_inventory_contents_changed)
		inventory.selected_changed.connect(_on_inventory_selected_changed)
		
		inventory_creature = inventory.entity as Creature
		if inventory_creature:
			inventory_creature.equipped_item_changed.connect(_on_inventory_creature_equipped_item_changed)


	update_info()





## Similar to item, but will not return dummy_item
## No getters here, since it should really only be used internally for signals
## Weird name to avoid variable shadowing
var item_inventory_only:Item = null:set=_set_item_inventory_only
func _set_item_inventory_only(val:Item):
	var old_val = item_inventory_only
	if old_val != val:
		if item_inventory_only:
			item_inventory_only.used.disconnect(_on_item_inventory_only_used)
			#item_inventory_only.equipped.disconnect(_on_item_inventory_only_equipped)
			item_inventory_only.amount_changed.disconnect(_on_item_inventory_only_amount_changed)
			item_inventory_only.tree_exiting.disconnect(_on_item_inventory_only_tree_exiting)
			item_inventory_only.gear_slot_set.disconnect(_on_item_inventory_only_gear_slot_set)
			item_inventory_only.details_changed.disconnect(_on_item_inventory_only_details_changed)
			#item_inventory_only.can_select_set.disconnect(_on_item_inventory_only_can_select_set)
		item_inventory_only = val
		if item_inventory_only:
			item_inventory_only.used.connect(_on_item_inventory_only_used)
			#item_inventory_only.equipped.connect(_on_item_inventory_only_equipped)
			item_inventory_only.amount_changed.connect(_on_item_inventory_only_amount_changed)
			item_inventory_only.tree_exiting.connect(_on_item_inventory_only_tree_exiting)
			item_inventory_only.gear_slot_set.connect(_on_item_inventory_only_gear_slot_set)
			item_inventory_only.details_changed.connect(_on_item_inventory_only_details_changed)
			#item_inventory_only.can_select_set.connect(_on_item_inventory_only_can_select_set)
		
		update_select_button_node()
		
		item_inventory_only_changed.emit(old_val)
	
## Emitted whenever item_inventory_only is changed
signal item_inventory_only_changed(old_item_inventory_only:Item)
	
	
@onready var select_button_default_size:Vector2 = %select_button.size
## Update whether the select button node is visible
func update_select_button_node():
	# TODO improve
	if item and show_select_button:
		%select_button.modulate.a = 1.0
	else:
		%select_button.modulate.a = 0.0
		#%select_button.position.x = size.x-%select_button.size.x #Vector2.ZERO
		#%select_button.size = size
	
	%select_button.disabled = not can_select if item else true
	
func update_use_button_node():
	if show_use_button and item_inventory_only and item_inventory_only.usable:
		%use_button.visible = true
		
		# TODO implement
		#if item_inventory_only.can_use()
		
		if show_select_button:
			%use_button.position = %select_button.position.x - %use_button.size.x
		else:
			%use_button.position = -%use_button.size.x
		
	else:
		%use_button.visible = false
	
# If set, inventory amount will be ignored in favour of a custom val
@export var item_amount:int = -1:set=_set_item_amount
func _set_item_amount(val:int):
	item_amount = val
	update_info()
	

	
## Amount to show in the view
var display_amount:int:get=_get_display_amount
func _get_display_amount() -> int:
	if show_custom_val:
		return item_amount
	elif item:
		return item.amount
	else:
		return -1
	
var show_custom_val:bool:get=_get_show_custom_val
func _get_show_custom_val() -> bool:
	if item_amount != -1:
		return true
	else:
		return false
		
var amount_colour:Color=Color.WHITE:set=_set_amount_colour
func _set_amount_colour(val:Color):
	$amount.add_theme_color_override("font_color",val)
	
var item_name_colour:Color=Color.WHITE:set=_set_item_name_colour
func _set_item_name_colour(val:Color):
	$item_name.add_theme_color_override("font_color",val)


func _ready():
	update_info()
		
func _on_inventory_contents_changed(changed_item:Item, _amount:int):
	if not item or changed_item.item_name != item.item_name:
		return

	update_info()
	
func _on_inventory_selected_changed(_old_selected:Item):
	pass
		
func _on_item_inventory_only_amount_changed(_item:Item, _changed:int):
	update_info()
	
func _on_inventory_creature_equipped_item_changed(_old_item:Item):
	update_info()
	
func _on_item_inventory_only_used(_item:Item):
	pass
	
func _on_item_inventory_only_equipped(_item:Item, _user:Creature):
	pass
	
func _on_item_inventory_only_gear_slot_set(_old_val:GearSlot):
	update_details()
	
func _on_item_inventory_only_details_changed():
	update_details()
	
func _on_item_inventory_only_tree_exiting():
	# Return early if we are just reparenting (e.g. from player level change)
	if is_instance_valid(item_inventory_only):
		if not item_inventory_only.is_queued_for_deletion():
			return
		
	item_inventory_only = null
		
## Whether or not to display item_name, override as required
func do_show_text() -> bool:
	if inventory or show_custom_val:
		return true
	else:
		return false
		
# Update information for amount/item_name, override as required (e.g. for Hotbar)
func update_details():
	if not item:
		$amount.visible = false
		$item_name.visible = false
		%equipper.visible = false
		return
	
	$amount.visible = true
	$item_name.visible = true
	
	if item.is_equipped:
		%equipper.visible = true
		var party_member := item.equipper as PartyMember
		if party_member:
			%equipper.text = "[%d]" % (party_member.party_index+1)
		else:
			%equipper.text = "[-]"
		$item_name.position.x = %equipper.get_rect().end.x
	else:
		%equipper.visible = false
		$item_name.position.x = %equipper.get_rect().position.x
		
	if show_max_amount and not show_custom_val:
		if item.max_amount > 1 or display_amount != 1:
			$amount.text = "x %d/%d" % [display_amount,item.max_amount]
		else:
			$amount.text = ""
	else:
		$amount.text = "x %d" % display_amount
		
	var text_colour:Color = Color.WHITE
	if inventory and inventory.entity:
		if item.usable and not item.can_use(inventory.entity):
			text_colour = Color.RED
	
	amount_colour = text_colour
	item_name_colour = text_colour
		
	var pretty_name:String  = item.pretty_name
	$item_name.text = pretty_name#item_name.capitalize()
	
	update_amount_node.call_deferred()
	
func update_amount_node():
	if not $amount.visible or not $amount.text: return
	
	var offset_x:int
	if do_override_amount_text_offset:
		offset_x = amount_text_offset
	elif parent_inventory_view:
		offset_x = parent_inventory_view.amount_text_offset
	else:
		offset_x = amount_text_offset

	var amount_x:float
	if apply_amount_text_offset_from_end:
		var start:Vector2
		if show_use_button:
			start = %use_button.position
		else:
			start = %select_button.position
		%select_button.position
		
		var amount_size:Vector2 = $amount.size
		amount_x = start.x - offset_x - amount_size.x
	else:
		var name_end:Vector2 = $item_name.get_rect().end
		amount_x = name_end.x + offset_x
		
	$amount.position.x = amount_x
		
	# Used to be size but doesn't seem to work
	custom_minimum_size.x = maxi($amount.get_rect().end.x, %select_button.get_rect().end.x)
	
	

func update_info():
	if item:# and (inventory or show_custom_val):
		$icon.visible = true
		$icon.texture = item.tex
		if item.is_equipped:
			$equipped_icon.visible = true
		else:
			$equipped_icon.visible = false
		update_details()
		
	else:
		$amount.visible = false
		$icon.visible = false
		$item_name.visible = false
		$equipped_icon.visible = false
		%equipper.visible = false
		
	update_select_button_node()
	update_use_button_node()
			

	
func _draw() -> void:	
	if not item:
		return


func _on_select_button_pressed() -> void:
	if not item_inventory_only:
		Err.err("Attempted to select item from InventoryItemView %s, but item_inventory_only was null")
		return
			

	# Was this Item already selected	
	var was_selected:bool = bool(item_inventory_only.inventory.selected_item == item_inventory_only)
	item_inventory_only.inventory.selected_item = item_inventory_only
	
			
func _on_use_button_pressed() -> void:
	Stage.qs(null, "use_item", {"item":item_inventory_only}, true)
