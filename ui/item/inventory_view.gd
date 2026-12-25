extends Control

class_name InventoryView

@export var inventory:Inventory:set=_set_inventory
func _set_inventory(val:Inventory):
	if inventory:
		inventory.contents_changed.disconnect(_on_inventory_contents_changed)
		inventory.selected_changed.disconnect(_on_inventory_selected_changed)
	inventory = val
	for child:Node in item_views_node.get_children():
		var item_view:InventoryItemView = child as InventoryItemView
		if item_view:
			item_view.inventory = inventory
	if inventory:
		inventory.contents_changed.connect(_on_inventory_contents_changed)
		inventory.selected_changed.connect(_on_inventory_selected_changed)
	update_info()
	
## If set, only Items in one of the listed categories will be displayed
@export var filter:Array = []:set=_set_filter
func _set_filter(val:Array):
	filter = val
	update_info()
	
@export_category("Show")
	
## If set, max amount of the Item is shown along with amount
@export var show_max_amount:bool = false
	
## Whether or not to show the item with a given item_name,
## if the item_name isn't in always_shown_item_names or never_shown_item_names
@export var default_show_items:bool = true
	
## Item names in this array will always have views, even if there is no item or a value of 0
@export var always_shown_item_names:Array[String] = []

## Item names in this array will always never have views
@export var never_shown_item_names:Array[String] = []
## If set, items that aren't usable won't have views
@export var only_show_usable:bool = false


@export_category("Display")
## Amount to offset the "amount" label from the end of the "item_name" label rect
## For InventoryItemView objects
@export var amount_text_offset:int = 16

## Maximum height of the view
@export var max_height:float = 196.0:set=_set_max_height
func _set_max_height(val:float):
	max_height = val
	#if is_node_ready() and not fit_scroll_to_background:
	#	$scroll.size.y = max_height
		
## If set, scroll container size will match background size (instead of view size)
@export var fit_scroll_to_background:bool = true
## If set, view size will match background size
@export var fit_size_to_background:bool = true

## All the views that are children of the item_views_node
var item_views:Array[InventoryItemView]:get=_get_item_views
func _get_item_views() -> Array[InventoryItemView]:
	var views:Array[InventoryItemView] = []
	for child:Node in item_views_node.get_children():
		var item_view := child as InventoryItemView
		if not item_view: continue
		views.append(item_view)
	return views

## Used to set the node path that the item views will be added to
@export_node_path var item_views_node_path:NodePath = "scroll/item_views"
@onready var item_views_node:BoxContainer:get=_get_item_views_node
func _get_item_views_node() -> BoxContainer:
	return get_node_or_null(item_views_node_path)
	
## The view scene to create when adding items
@export var item_view_scene:PackedScene = preload("res://ui/item/inventory_item_view.tscn")

## If true, default background node used and resized
@export var use_default_background:bool = true:set=_set_use_default_background
func _set_use_default_background(val:bool):
	use_default_background = val
	if use_default_background:
		$background.visible = true
	else:
		$background.visible = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	max_height = max_height
	update_info()
	
# Get all children of this Inventory that are InventoryItemViews
func get_view_nodes() -> Array[InventoryItemView]:
	var views:Array[InventoryItemView] = []
	
	for node:Node in item_views_node.get_children():
		var item_view := node as InventoryItemView
		if item_view:
			views.append(item_view)
				
	return views
	
func update_info():
	
	var existing_views := get_view_nodes()
	
	# Clear if no inventory
	if not inventory:
		for item_view:InventoryItemView in existing_views:
			item_view.queue_free()
	else:
		var new_views:Array[InventoryItemView] = []
		
		# Ensure always shown views exist
		for item_name:String in always_shown_item_names:
			if not get_view_of_name(item_name):
				var item_view:InventoryItemView = item_view_scene.instantiate()
				item_view.show_max_amount = show_max_amount
				item_view.item_name = item_name
				item_view.inventory = inventory
				new_views.append(item_view)

		
		# Create new views for added items
		for item:Item in inventory.items:
			if not get_view_of(item) and not item.item_name in always_shown_item_names:
				
				if not default_show_items:
					continue
				if item.item_name in never_shown_item_names or (only_show_usable and not item.usable):
					continue
					
				var item_view:InventoryItemView = item_view_scene.instantiate() as InventoryItemView
				item_view.show_max_amount = show_max_amount
				
				# Set this first for valid item_inventory_only
				item_view.inventory = inventory
				#item_view.item_name = item.item_name
				item_view.item = item
				
				
				new_views.append(item_view)
				
		# Remove views with no item
		for view:InventoryItemView in existing_views:
			if (not view.item or view.item.amount == 0):
				if not view.item_name in always_shown_item_names:
					view.queue_free()
			
		# Add new views
		for item_view:InventoryItemView in new_views:
			item_view.parent_inventory_view = self
			item_views_node.add_child(item_view)
			
	# Filter what views to display
	if not filter:
		for view:InventoryItemView in item_views:
			view.visible = true
	else:
		for view:InventoryItemView in item_views:
			if view.item.item_category in filter:
				view.visible = true
			else:
				view.visible = false
			
	call_deferred("update_background")
	#update_background()
			
func update_background():
	var background_height:float = 0
	if item_views_node.get_child_count()-1 >= 0:
		var last_view:InventoryItemView = item_views_node.get_child(item_views_node.get_child_count()-1) as InventoryItemView
		var view_height:int = 8
		
		if use_default_background:
			#var prev_view:InventoryItemView = null
			#var item_view:InventoryItemView = null
			#for node:Node in item_views_node.get_children():
			#	prev_view = item_view
			#	item_view = node as InventoryItemView
			#	if item_view and item_view.visible:
			#		background_height += item_view.size.y + item_views_node.get_theme_constant("separation")# size.y
			background_height = item_views_node.get_rect().size.y #+ $scroll.position.y

			#$scroll.size.y = background_height
			
			#background_height = $scroll.get_rect().end.y
			
		background_height = minf(background_height, max_height)
		if fit_size_to_background:
			size.y = background_height
			#set_deferred("size:y",background_height)
		
		$background.set_deferred("size:y",background_height)
		# Keeps leading to warnings
		#$background.size.y = background_height
		if fit_scroll_to_background:
			$scroll.size.y = background_height
			# Keeps leading to warnings
			#$scroll.set_deferred("size:y",background_height)
			

		#if background_height:
		#	$background.visible = true
		#else:
		#	$background.visible = false
				
	
## Get the InventoryItemView of an Item, if one exists
func get_view_of(item:Item) -> InventoryItemView:
	for node:Node in item_views_node.get_children():
		var item_view := node as InventoryItemView
		if item_view:
			if item_view.item == item and not item_view.is_queued_for_deletion():
				return item_view
	return null
	
## Get the InventoryItemView of an item with a set name, if one exists
func get_view_of_name(item_name:String) -> InventoryItemView:
	for node:Node in item_views_node.get_children():
		var item_view := node as InventoryItemView
		if item_view:
			if item_view.item_name == item_name:
				return item_view
	return null
		
func _on_inventory_contents_changed(_item:Item, _amount:int):
	update_info()
	
func _on_inventory_selected_changed(_old_item:Item):
	# Scroll to pos in this Inventory
	var scroll_y:float = 0.0
	if inventory.selected_item:
		Sound.play("item_select", true)
		var view:InventoryItemView = get_view_of(inventory.selected_item)
		if view:
			scroll_y = view.position.y - ($scroll.size.y/2) + view.size.y
		
	# Called deferred since apparently we should do that
	# if called before readt
	$scroll.set_deferred("scroll_vertical", scroll_y)

	
func _input(ev:InputEvent):
	pass

				


func _on_item_views_child_entered_tree(_node: Node) -> void:
	call_deferred("update_background")


func _on_item_views_item_rect_changed() -> void:
	call_deferred("update_background")


func _on_background_resized() -> void:
	call_deferred("update_background")
