extends Control

class_name SettingsList

## If set, Action name used to highlight next SettingsControl
@export var highlight_next_action:String = "down"
## If set, Action name used to highlight prev SettingsControl
@export var highlight_prev_action:String = "up"

var settings:Array[SettingsControl]:get=_get_settings
func _get_settings() -> Array[SettingsControl]:
	var s_list:Array[SettingsControl] = []
	for node:Node in %list.get_children():
		if not node is SettingsControl:
			continue
		s_list.append(node)
	return s_list
	
var highlighted_control:SettingsControl = null:get=_get_highlighted_control,set=_set_highlighted_control
var _highlighted_control:SettingsControl = null
func _get_highlighted_control() -> SettingsControl:
	return _highlighted_control
func _set_highlighted_control(val:SettingsControl):
	var old_highlighted_index:int = _highlighted_index
	_highlighted_control = val
	_highlighted_index = settings.find(_highlighted_control)
	update_highlight_info(old_highlighted_index)
		
var highlighted_index:int:get=_get_highlighted_index,set=_set_highlighted_index
var _highlighted_index:int = -1
func _get_highlighted_index() -> int:
	return _highlighted_index
func _set_highlighted_index(val:int):
	var old_highlighted_index:int = _highlighted_index
	_highlighted_index = val
	_highlighted_control = settings[_highlighted_index] if _highlighted_index != -1 else null
	update_highlight_info(old_highlighted_index)
	
func update_highlight_info(old_index:int):
	if old_index != -1:settings[old_index].highlighted = false
	
	
	if _highlighted_index != -1:
		settings[_highlighted_index].highlighted = true
	else:
		for sc:SettingsControl in settings:
			sc.highlighted = false
		
	highlighted_index_set.emit(old_index)
	if highlighted_index != old_index:
		Sound.play("dialog_character_reveal")
	
signal highlighted_index_set(old_val:int)

func _ready() -> void:
	for control:SettingsControl in settings:
		control.val_changed.connect(_on_settings_val_changed)
		
func _on_settings_val_changed(_control:SettingsControl, _old_val):
	pass

func highlight_next():
	var cs:Array[SettingsControl] = settings
	var new_i:int = (highlighted_index+1) % settings.size()
	while new_i < cs.size() and not cs[new_i].can_highlight():
		new_i += 1
	if new_i < cs.size() and cs[new_i].can_highlight():
		highlighted_control = cs[new_i]
	else:
		# Just pick the first one
		for ctl:SettingsControl in cs:
			if ctl.can_highlight():
				highlighted_control = ctl
				return
		highlighted_control = null

func highlight_prev():
	var cs:Array[SettingsControl] = settings
	var new_i:int
	if highlighted_index == -1 or highlighted_index == 0:
		new_i = cs.size() -1
	else :
		new_i = highlighted_index - 1
		
	while new_i >= 0 and not cs[new_i].can_highlight():
		new_i -= 1
		
	if new_i >= 0 and cs[new_i].can_highlight():
		highlighted_control = cs[new_i]
	else:
		# Just pick the last one
		for i in range(cs.size()-1, -1, -1):
			if cs[i].can_highlight():
				highlighted_control = cs[i]
				return
		highlighted_control = null

func _input(ev: InputEvent) -> void:
	
	if highlight_next_action and ev.is_action_pressed(highlight_next_action):
		highlight_next()
		
	elif highlight_prev_action and ev.is_action_pressed(highlight_prev_action):
		highlight_prev()
