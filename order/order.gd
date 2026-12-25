extends Node

class_name Order

const BASE_ORDER_PATH:String = "res://order/orders/"

## Name of Order
@export var order_name:String:get=_get_order_name,set=_set_order_name
func _get_order_name() -> String:
	if _order_name_override:
		return _order_name_override
	var file_name:String = scene_file_path.get_file().trim_suffix(".tscn")
	var o_name:String = file_name.capitalize()
	return o_name
	
var _order_name_override:String = ""
func _set_order_name(val:String):
	_order_name_override = val

var pretty_order_name:String:
	get: return get_pretty_name()
	
## How the Order will appear in OrderView,
## override as required
func get_pretty_name() -> String:
	return order_name.capitalize()

## WHether this Order is created from a Stage or because there are no Stages queued to execute
@export var base:bool = true

## If set, corresponding DialogueResponse of Order will be based on this text instead of order_nmae
@export var order_response_text_override:String = ""

var order_response_text:String:
	get: return order_response_text_override if order_response_text_override else order_name

## If set, texture to use for OrderView
@export var bg_tex:Texture2D = null

## If set != -1, where to display in OrderViewList
@export var base_preferred_view_slot:int = -1

## Alternate lower priority slots to use if base_preferred_view_slot not available
@export var alt_preferred_view_slots:Array[int] = []

## Used to determine positioning when there are two OrderViews with same preferred slot
@export var preferred_view_slot_priority:float = 0.0

var preferred_view_slot:int:get=_get_preferred_view_slot
func _get_preferred_view_slot():
	return get_preferred_view_slot()

## Can override for more dynamic slot pickining
func get_preferred_view_slot() -> int:
	return base_preferred_view_slot

## Execute the order
func execute():
	print("execute %s" % self)
	executed.emit(self)
	
## Emitted when execute() called
signal executed(order:Order)

## Make a new Order
static func mo(new_order_name:String, kwargs:Dictionary[String,Variant]={}) -> Order:
	# Attempt to make via scene
	var scene_path:String = g.scene_path_from_name(new_order_name, g.NameType.ORDER)
	
	
	var new_order:Order = null
	if not ResourceLoader.exists(scene_path):
		scene_path = g.scene_path_from_name(new_order_name+"_order", g.NameType.ORDER)
	if not ResourceLoader.exists(scene_path):
		scene_path = g.scene_path_from_name(new_order_name.to_snake_case(), g.NameType.ORDER)
	if not ResourceLoader.exists(scene_path):
		scene_path = g.scene_path_from_name(new_order_name.to_snake_case()+"_order", g.NameType.ORDER)
	if not ResourceLoader.exists(scene_path):
		scene_path = g.scene_path_from_name("generic_order", g.NameType.ORDER)


	new_order = load(scene_path).instantiate()
	new_order.order_name = new_order_name
		
	for k:String in kwargs:
		var v = kwargs[k]
		new_order.set(k,v)
		
	return new_order
	
func _to_string() -> String:
	if not is_instance_valid(self):
		return "-INV-"
		
	var s:String =  "%s(%s)" % [pretty_order_name, order_name]
	return s
