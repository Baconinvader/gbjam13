extends Control

class_name GearSlotView

## Border colour to display when is_selected true
@export var selected_border_colour:Color = Color(0.5, 1.0, 1.0, 0.75)

var gear_slot:GearSlot:set=_set_gear_slot
func _set_gear_slot(val:GearSlot):
	if gear_slot:
		gear_slot.item_set.disconnect(_on_gear_slot_item_set)
		gear_slot.item_details_changed.disconnect(_on_gear_slot_item_details_changed)
	gear_slot = val
	if gear_slot:
		gear_slot.item_set.connect(_on_gear_slot_item_set)
		gear_slot.item_details_changed.connect(_on_gear_slot_item_details_changed)
	update_info()
		
func _on_gear_slot_item_set(old_item:Item):
	update_info()
	if old_item != gear_slot.item and gear_slot.item:
		Sound.play("blip1")
	
func _on_gear_slot_item_details_changed():
	update_info()
	
func update_info():
	if not gear_slot or not gear_slot.item:
		%item_name.text = ""
		%icon.texture = null
		return
		
	%item_name.text = gear_slot.item.pretty_name
	%icon.texture = gear_slot.item.tex
	
## NOT set by select_button directly
## Whether or not this is the currently selected GearSlotView
var is_selected:bool = false:
	set(val):
		is_selected = val
		queue_redraw()
	
## Emitted when clicked
signal selected(view:GearSlotView)

func _on_select_button_pressed() -> void:
	selected.emit(self)
	Sound.play("blip2")
	
func _draw():
	if is_selected:
		var r:Rect2 = get_rect()
		r.position = Vector2.ZERO
		draw_rect(r, selected_border_colour, false, 4)
