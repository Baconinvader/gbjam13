extends SettingsControl

class_name SettingsSaveControl

var save_info:SaveInfoData


@export var save_name:String:
	set(val):
		save_name = val
		if is_node_ready(): update_info()
		
		
var _can_save:bool = true
## If not set, saving dissallowed
@export var can_save:bool = true:
	get:
		return _can_save
	set(val):
		_can_save = val
		if is_node_ready(): update_info()
		
var _can_load:bool = true
## If not set, loading dissallowed
@export var can_load:bool = true:
	get:
		if not save_exists: return false
		return _can_load
	set(val):
		_can_load = val
		if is_node_ready(): update_info()
		
var save_exists:bool:
	get:
		return ResourceLoader.exists(Save.get_save_path(save_name))

func _ready() -> void:
	super()
		
func can_highlight() -> bool:
	if not super(): return false
	if not can_save and not can_load:
		return false
	return true
	
func update_info():
	super()
	if save_exists:
		save_info = Save.load_info_from_file(save_name)
	
	var name_text:String = "%s:" % setting_name
	
	var cl:bool = can_load
	var cs:bool = can_save
	
	if cl: name_text += " A - Load"
	if cs:
		if cl: name_text += ","
		name_text += " B - Save"
		
	%name.text = name_text
	
	if save_exists and save_info:
		%save_info.text = " - %s" % save_info.info
	else:
		%save_info.text = " - %s" % "EMPTY"
		
	if not cl and not cs:
		visible = false
		
func _input(ev: InputEvent) -> void:
	if not highlighted:
		return
		
	if ev.is_action_pressed("b") and can_save:
		Save.save_to_file(save_name)
		
		update_info()
		var t:Tween = create_tween()
		t.tween_interval(1.0)
		t.tween_callback(update_info)
		
		Sound.play("button_select")
		get_viewport().set_input_as_handled()
		
	elif ev.is_action_pressed("a") and can_load:
		if save_exists:
			if g.level:
				Save.load_from_file(save_name, true)
				#g.level.queue_save = Save.load_from_file(save_name, false)
			else:
				Save.load_from_file(save_name, true)
			Sound.play("button_select")
		else:
			g.reset.emit()
			g.save_loaded.emit(null)
			#Save.save_to_file(save_name)
			Sound.play("button_select")
			get_viewport().set_input_as_handled()
		
