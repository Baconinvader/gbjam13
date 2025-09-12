extends Control

class_name InventoryItemView

## Expected size for $icon, used to calculate scale of icon gfx
const DEFAULT_ICON_SIZE:int = 32.0


## Modulate colour to use on icon when using item
@export var use_flash_colour:Color = Color.CORAL
## Time to display flash colour on icon when using item
@export var use_flash_time:float = 0.2

## Line size for the caption animation when using the item
@export var use_anim_line_length:int = 8
## Width of the lines for the caption animation when using the item
@export var use_anim_line_width:int = 4
## Start point for the caption animation when using the item
@export var use_anim_line_start:float = 0.2
## End point for the caption animation when using the item
@export var use_anim_line_end:float = 1.2
## Colour for the caption animation when using the item
@export var use_anim_colour:Color = Color.LIGHT_SKY_BLUE

@export var equip_anim_colour:Color = Color.YELLOW_GREEN


## Whether or not the use flash is currently being performed
var doing_use_flash:bool = false
## If doing equip variant
var doing_equip_flash:bool = false
var use_flash_time_left:float = 0.0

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

## The InventoryView that this is a achild of, if any
## Set via InventoryView
var parent_inventory_view:InventoryView

## Item to monitor
@export var item_name:StringName = "":set=_set_item_name
func _set_item_name(val:StringName):
	
	var old_item_name:StringName = item_name
	item_name = val
	if old_item_name or not dummy_item:
		if dummy_item:
			dummy_item.free()
			
		if item_name:
			dummy_item = Item.from_data(item_name, 0)
			if dummy_item == null:
				Err.err("No item found for view with item_name \"%s\" " % item_name)
			add_child(dummy_item)
		else:
			dummy_item = null
			
	update_item_inventory_only()
	
	update_info()
	
## If set, max amount of the item is shown along with amount
@export var show_max_amount:bool = false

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
	

## Dummy node used in the case that Inventory doesn't have the item
var dummy_item:Item = null
## Item node this view is referencing (set automatically via item_name)
## If the Item doesn't exist, then dummy_item is used (so tex can be set)
var item:Item:get=_get_item
func _get_item() -> Item:
	if not inventory:
		return dummy_item
	var inventory_item:Item = inventory.item_from_name(item_name)
	if not inventory_item:
		return dummy_item
	return inventory_item
	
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

		update_item_inventory_only()
	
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
			item_inventory_only.equipped.disconnect(_on_item_inventory_only_equipped)
			item_inventory_only.amount_changed.disconnect(_on_item_inventory_only_amount_changed)
			item_inventory_only.tree_exiting.disconnect(_on_item_inventory_only_tree_exiting)
		item_inventory_only = val
		if item_inventory_only:
			item_inventory_only.used.connect(_on_item_inventory_only_used)
			item_inventory_only.equipped.connect(_on_item_inventory_only_equipped)
			item_inventory_only.amount_changed.connect(_on_item_inventory_only_amount_changed)
			item_inventory_only.tree_exiting.connect(_on_item_inventory_only_tree_exiting)
		
		update_select_button_node()
		
		item_inventory_only_changed.emit(old_val)
	
## Emitted whenever item_inventory_only is changed
signal item_inventory_only_changed(old_item_inventory_only:Item)
	
## Update the item_inventory_only variable based on item_name and inventory
func update_item_inventory_only():
	# Used to update signals
	if not inventory:
		item_inventory_only = null
		return
		
	var inventory_item:Item = inventory.item_from_name(item_name)
	if inventory_item != item_inventory_only:
		item_inventory_only = inventory_item
	
## Update whether the select button node is visible
func update_select_button_node():	
	if click_to_select:
		if item_inventory_only and item_inventory_only.can_use(inventory.owner):
			$select_button.visible = true
		else:
			$select_button.visible = false
	else:
		$select_button.visible = false
	
# If set, inventory amount will be ignored in favour of a custom val
@export var item_amount:int = -1:set=_set_item_amount
func _set_item_amount(val:int):
	item_amount = val
	update_info()
	

## If set, clicking this InventoryItemView makes it the selected item
@export var click_to_select:bool=true:set=_set_click_to_select
func _set_click_to_select(val:bool):
	click_to_select = val
	update_select_button_node()
## If set and click_to_select set, then clicking this InventoryItemView
## not only selects but also uses the item
@export var click_to_use:bool=true
## If set and click_to_select set, then clicking this InventoryItemView
## not only selects but also equips the item
## This overrides click_to_use UNLESS the item is already equipped
## If click_to_use NOT set, then item will be unequipped if equipped
@export var click_to_equip:bool=true
	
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
		
	update_item_inventory_only()
	
	update_info()
	
func _on_inventory_selected_changed(_old_selected:Item):
	queue_redraw()
	if inventory.selected_item == item_inventory_only and click_to_select and $select_button.visible:
		$select_button.grab_focus()
		
func _on_item_inventory_only_amount_changed(_item:Item, _changed:int):
	update_info()
	
func _on_inventory_creature_equipped_item_changed(_old_item:Item):
	update_info()
	
func _on_item_inventory_only_used(_item:Item):
	create_use_flash(false)
func _on_item_inventory_only_equipped(_item:Item, _user:Creature):
	create_use_flash(true)
	
## Create the use flash animation (or it's equip variant)
## Used to signifify item interaction
func create_use_flash(is_equip:bool):
	var t:Tween = create_tween()
	if is_equip:
		t.tween_property(self, "doing_equip_flash", true, 0.0)
	else:
		t.tween_property(self, "doing_use_flash", true, 0.0)
	t.tween_property(self, "use_flash_time_left", use_flash_time, 0.0)
	
	t.tween_property($icon, "modulate", use_flash_colour, 0.0)
	t.tween_property($icon, "modulate", Color.WHITE, use_flash_time)
	
	if is_equip:
		t.tween_property(self, "doing_equip_flash", false, 0.0)
	else:
		t.tween_property(self, "doing_use_flash", false, 0.0)
		
	t.tween_callback(queue_redraw)
	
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
		return
	
	$amount.visible = true
	$item_name.visible = true
		
	if show_max_amount and not show_custom_val:
		if item.max_amount > 1 or display_amount != 1:
			$amount.text = "x %d/%d" % [display_amount,item.max_amount]
		else:
			$amount.text = ""
	else:
		$amount.text = "x %d" % display_amount
		
	var pretty_name:String  = item.pretty_name

	$item_name.text = pretty_name#item_name.capitalize()
	
	var offset_x:int
	if do_override_amount_text_offset:
		offset_x = amount_text_offset
	elif parent_inventory_view:
		offset_x = parent_inventory_view.amount_text_offset
	else:
		offset_x = amount_text_offset

	var name_end:Vector2 = $item_name.get_rect().end
	$amount.position.x = name_end.x + offset_x
	# Used to be size but doesn't seem to work
	custom_minimum_size.x = $amount.get_rect().end.x
	
	var text_colour:Color = Color.WHITE
	if inventory and inventory.entity:
		if item.usable and not item.can_use(inventory.entity):
			text_colour = Color.RED
	
	amount_colour = text_colour
	item_name_colour = text_colour

func update_info():
	if item and (inventory or show_custom_val):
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
		
	update_select_button_node()
		
	var diff:int = display_amount-old_amount
	old_amount = display_amount
	if diff:
		if show_val_change_effect:
			make_change_effect(diff)
			
## Make the text effect that shows a difference
func make_change_effect(diff:int):
	var effect_text:String
	var effect_colour:Color
	if diff > 0:
		effect_text = "+%d" % diff
		effect_colour = Color.LAWN_GREEN
	else:
		effect_text = "%d" % diff
		effect_colour = Color.ORANGE_RED
	
	var effect_pos:Vector2 = $amount.position
	effect_pos += Vector2(16,24)
	Effect.make_text_effect(effect_text, effect_colour, effect_pos, self)
	
func _physics_process(delta: float) -> void:
	if doing_use_flash or doing_equip_flash:
		use_flash_time_left -= delta
		queue_redraw()
		
		
#		## Line size for the caption animation when using the item
#@export var use_anim_line_length:int = 4
### Start point for the caption animation when using the item
#@export var use_anim_line_start:float = 0.2
### End point for the caption animation when using the item
#@export var use_anim_line_end:float = 2.0
	
func _draw() -> void:	
	if not item or item == dummy_item:
		return
		
	if item.is_selected:
		draw_selected()
		
	if doing_use_flash or doing_equip_flash:
		draw_use_flash(doing_equip_flash)
		
## Draw the use flash anim caption effect
## If is_equip set, the equip anim variant is used instead
func draw_use_flash(is_equip:bool=false):
	var frac:float = 1.0 - (use_flash_time_left / use_flash_time)
	
	var icon_size:Vector2 = $icon.size
	var icon_scale:Vector2 = icon_size / DEFAULT_ICON_SIZE
	var start_point:Vector2 = -lerpf(use_anim_line_start, use_anim_line_end, frac) * 0.5 * icon_size
		

	var up_vec:Vector2 = Vector2(0, use_anim_line_length) * icon_scale
	var right_vec:Vector2 = Vector2(use_anim_line_length, 0) * icon_scale
	
	# Upleft, Upright, Downleft, Downright
	for mult:Vector2 in [Vector2(1,1), Vector2(-1,1), Vector2(1,-1), Vector2(-1,-1)]:
		var p0:Vector2 = start_point*mult
		var p1:Vector2 = up_vec*mult
		var p2:Vector2 = right_vec*mult
		
		p0 += icon_size*0.5
		
		var colour:Color
		if is_equip:
			colour = equip_anim_colour
		else:
			colour = use_anim_colour
		draw_line(p0, p0+p1, colour, use_anim_line_width)
		draw_line(p0, p0+p2, colour, use_anim_line_width)

## Draw border/underline stuff when this item is selected
## Override as required
func draw_selected():
	var border_rect:Rect2 = get_rect()
	border_rect.size.x = $amount.get_rect().end.x
	border_rect.position = Vector2.ZERO
	border_rect = border_rect.grow(-1)
	draw_rect(border_rect, Color.BLACK, false, 2)
	
	
	var name_rect:Rect2 = $item_name.get_rect()
	var l1:Vector2 = name_rect.position + Vector2(0.0, name_rect.size.y - 2)
	var l2:Vector2 = name_rect.position + Vector2(name_rect.size.x, name_rect.size.y - 2)
	draw_line(l1, l2, Color.DARK_RED, 4, false)
	

		


func _on_select_button_pressed() -> void:
	if not item_inventory_only:
		Err.err("Attempted to select item from InventoryItemView %s, but item_inventory_only was null")
		return
			
	var user:Entity = inventory.owner
	if user == g.player:
		if not is_instance_valid(g.player.input_action):
			return
		
	# Was this Item already selected	
	var was_selected:bool = bool(item_inventory_only.inventory.selected_item == item_inventory_only)
	item_inventory_only.inventory.selected_item = item_inventory_only
	
	if click_to_use or click_to_equip:
		if user:
			if click_to_equip and item_inventory_only.equipper != user and item_inventory_only.can_equip(user):
				item_inventory_only.equip(user)
			elif click_to_use and item_inventory_only.can_use(user):
				item_inventory_only.use(user)
			
