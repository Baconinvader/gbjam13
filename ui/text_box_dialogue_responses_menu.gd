@icon("res://addons/dialogue_manager/assets/responses_menu.svg")
extends DialogueResponsesMenu

class_name TextBoxDialogueResponsesMenu 

## The action for selecting previous dialogue option
@export var sel_prev_action:StringName = &"up"

@export var sel_next_action:StringName = &"down"

var focused_item:Control:get=_get_focused_item,set=_set_focused_item
func _get_focused_item() -> Control:
	return _focused_item
func _set_focused_item(val:Control):
	_focused_item = val
	_focused_index = get_menu_items().find(_focused_item)
	if _focused_item:
		_focused_item.grab_focus()
	
var _focused_item:Control = null

## Index in items list of focused item
var focused_index:int = -1:get=_get_focused_index,set=_set_focused_index
func _get_focused_index() -> int:
	return _focused_index
func _set_focused_index(val:int):
	_focused_index = val
	if _focused_index == -1:
		_focused_item = null
	else:
		_focused_item = get_menu_items()[_focused_index]
	
	if _focused_item:
		_focused_item.grab_focus()
var _focused_index:int = -1

func _on_response_mouse_entered(_item: Control) -> void:
	pass
	
func _configure_focus() -> void:
	super()
	for item:Control in get_menu_items():
		item.focus_mode = Control.FOCUS_CLICK
		
func _on_focus_changed(control: Control) -> void:
	super(control)
	if control in get_menu_items():
		focused_item = control
		
func _input(event: InputEvent) -> void:
	if not visible: return
	var item:Control = focused_item
	if not item: return
	if "Disallowed" in item.name: return
	
	var response = item.get_meta("response")
	
	var a_pressed:bool = event.is_action_pressed(&"a" if next_action.is_empty() else next_action)
	var item_list = get_menu_items()
	if a_pressed and item in item_list:
		get_viewport().set_input_as_handled()
		response_selected.emit(response)
		
	var down_pressed:bool = event.is_action_pressed(&"down" if sel_next_action.is_empty() else sel_next_action)
	if down_pressed and item in get_menu_items():
		get_viewport().set_input_as_handled()
		
		var new_index:int = (_focused_index + 1) % item_list.size()
		focused_index = new_index
		
	var up_pressed:bool = event.is_action_pressed(&"up" if sel_prev_action.is_empty() else sel_prev_action)
	if up_pressed and item in get_menu_items():
		get_viewport().set_input_as_handled()
		
		var new_index:int = (_focused_index - 1) % item_list.size()
		focused_index = new_index
		
func _on_response_gui_input(_event: InputEvent, item: Control, _response) -> void:
	if "Disallowed" in item.name: return

	
	
	#if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
	#	get_viewport().set_input_as_handled()
	#	response_selected.emit(response)
	#elif event.is_action_pressed(&"ui_accept" if next_action.is_empty() else next_action) and item in get_menu_items():
	#	get_viewport().set_input_as_handled()
	#	response_selected.emit(response)
		
	
