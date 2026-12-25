extends Node

class_name OrderManager

## List of potential orders that can be chosen
## Can also include null values for OrderListView positioning
var orders:Array[Order] = []

func set_orders(order_list:Array[Order]):
	var old_orders:Array[Order] = orders.duplicate()
	for old_order:Order in old_orders:
		old_order.executed.disconnect(_on_order_executed)
		
	orders = order_list
	for new_order:Order in orders:
		new_order.executed.connect(_on_order_executed)
	
	orders_set.emit(old_orders)
	
## Emitted when any Order in orders executed
signal order_executed(order:Order)
	
## Emitted when orders set
signal orders_set(old_orders:Array[Order])
		
## Set the orders displayed with specified names
func set_order_names(name_list:Array[String], base:bool=false):
	var order_list:Array[Order] = []
	for order_name:String in name_list:
		if order_name:
			var new_order:Order = Order.mo(order_name)
			new_order.base = base
			order_list.append(new_order)
		else:
			order_list.append(null)
	set_orders(order_list)
	
func _on_order_executed(order:Order):
	order_executed.emit(order)
	

## Set the Orders when there are no queued stages, called by StageManager
func add_new_base_orders():
	var order_list:Array[Order] = []
	
	#for dir:Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
	#	var move_order:MoveOrder = Order.mo("move_order", {"dir":dir})
	#	order_list.append(move_order)
	var oa:Array[Order] = g.party.get_base_orders()
	order_list.append_array(oa)
	
	for order:Order in order_list:
		order.base = true
	
	set_orders(order_list)
	
func _ready() -> void:
	g.main_ready.connect(_on_main_ready)
	g.game_over.connect(_on_game_over_or_won)
	g.game_won.connect(_on_game_over_or_won)
	
func _on_main_ready():
	setup()
	
func setup():
	set_orders([])
	
func _on_game_over_or_won():
	set_orders([])
		
