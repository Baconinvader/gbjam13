extends Control

class_name OrderViewList

## Whether or not any of the OrderView buttons can be clicked
@export var enabled:bool=true:set=_set_enabled
func _set_enabled(val:bool):
	enabled = val
	for view:OrderView in order_views:
		view.enabled = enabled

## All OrderViews in grid, set in reset_views
var order_views:Array[OrderView] = []

## ALl the Orders in the order_views list
var orders:Array[Order]:get=_get_orders
func _get_orders() -> Array[Order]:
	var order_list:Array[Order] = []
	for view:OrderView in order_views:
		if not view.order:
			continue
			
		order_list.append(view.order)
	return order_list
	
## Emitted when any Order executed,
## prefer to use OrderManager now
signal order_executed(order:Order)

func _ready():
	reset_views()
	g.main_ready.connect(_on_main_ready)
	
func _on_main_ready():
	setup()
	
func setup():
	g.order_manager.orders_set.connect(_on_order_manager_orders_set)
	
func _on_order_manager_orders_set(val:Array[Order]):
	set_orders(g.order_manager.orders)
	
## (Re)create the OrderViews
func reset_views():
	for view:OrderView in order_views:
		view.free()
		
	for i in 9:
		var order_view:OrderView = load("res://ui/order/order_view.tscn").instantiate()
		order_view.enabled = enabled
		%grid.add_child(order_view)
		order_views.append(order_view)
		order_view.pressed.connect(_on_order_view_pressed)
		
## Set the orders displayed in the OrderViews.
## Can also pass in null values
func set_orders(order_list:Array[Order]):
	
	# Determine which slots each order will go
	var slotting_finished:bool = false
	var slots:Dictionary[int, Array] = {}
	for i in order_views.size():
		slots[i] = []
	for i:int in order_list.size():
		var order:Order = order_list[i]
		
		var slot_i:int = i
		if order and order.preferred_view_slot != -1: slot_i = order.preferred_view_slot
		slots[slot_i].append(order)
		
	# Sort slots based on preferred slots and priority
	var no_pref_slot_orders:Array[Order]
	while not slotting_finished:
		slotting_finished = true
		no_pref_slot_orders.clear()
		for i in order_views.size():
			if slots[i].size() > 1:
				slotting_finished = false
				slots[i].sort_custom(
					func(a: Order, b: Order): return a.preferred_view_slot_priority > b.preferred_view_slot_priority
				)
				
				# Move every Order outside of the first (i.e. one with highest priority) to a different slot
				var conflict_i:int = 1
				while slots[i].size() > 1:
					var next_pref_slot = -1
					if slots[i][conflict_i].alt_preferred_view_slots.size() > conflict_i-1:
						next_pref_slot = slots[i][conflict_i].alt_preferred_view_slots[conflict_i-1]

					if next_pref_slot == -1:
						# No preferred slot found
						no_pref_slot_orders.append(slots[i][conflict_i])
					else:
						slots[next_pref_slot].append(slots[i][conflict_i])
					
					# Remove from current slot
					slots[i].remove_at(conflict_i)
				
		# Find empty slots to place Orders that have no preferred slot at this level
		if not slotting_finished and no_pref_slot_orders:
			for i in order_views.size():
				if slots[i].is_empty():
					var order_to_slot:Order = no_pref_slot_orders.pop_front()
					slots[i].append(order_to_slot)
					if no_pref_slot_orders.is_empty(): break
				
	# Actually place the right orders in the slots
	for i in slots:
		var view:OrderView = order_views[i]
		if slots[i]:
			var order:Order = slots[i][0]
			view.order = order
			view.modulate.a = 1.0
		else:
			view.order = null
		
	#for i in mini(order_views.size(), order_list.size()):
	#	var order:Order = order_list[i]
	#	var view:OrderView
		
	#	var slot_i:int = i
	#	if order and order.preferred_view_slot != -1:
	#		slot_i = order.preferred_view_slot
		
	#	view = order_views[slot_i]
	#	view.order = order
	#	view.modulate.a = 1.0
		
	# Clear remaining views
	for view:OrderView in order_views:
		if not view.order or not view.order in order_list:
			view.order = null
			view.modulate.a = 0.0
		
		

		
func _on_order_view_pressed(view:OrderView):
	if not view.order:
		Err.err("No order found for pressed OrderView %s" % view)
		return
	
	view.order.executed.connect(_on_view_order_executed, CONNECT_ONE_SHOT)
	view.order.execute()
	
func _on_view_order_executed(order:Order):
	order_executed.emit(order)
	
