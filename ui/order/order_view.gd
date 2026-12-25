extends Control

class_name OrderView

## Whether or not button can be clicked
@export var enabled:bool=true:set=_set_enabled
func _set_enabled(val:bool):
	var old_val:bool = enabled
	enabled = val
	if old_val != val:
		update_info()

var order:Order:set=_set_order
func _set_order(val:Order):
	var old_val:Order = order
	if val == old_val: return
	
	if order:
		if order.get_parent() == %order_base:
			order.queue_free()
		else:
			Err.warn("Couldn't find current order of OrderView %s: %s as order_base child" % [self, order])
	
	order = val
	
	if order:
		%order_base.add_child(order)
	
	update_info()
	
## Emitted when button pressed
signal pressed(view:OrderView)
	
func update_info():
	if not order:
		%order_bg.texture = null
		%order_name.text = "[NO ORDER]"
		$order_details.text = "[NO DETAILS]"
		%button.disabled = true
		return
		
	%order_bg.texture = order.bg_tex
	%order_name.text = order.pretty_order_name
	%order_details.text = order.scene_file_path.get_file().trim_suffix(".tscn")
	%button.disabled = not enabled
	
	
	
func _on_button_pressed() -> void:
	if not g.order_blockers:
		Sound.play("execute_order")
		pressed.emit(self)
