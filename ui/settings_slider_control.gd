extends SettingsControl

class_name SettingsSliderControl

## Name of global property this SettingsSliderControl actually controls
@export var global_prop_name:String:
	set(val):
		global_prop_name = val
		update_info()

@export var min_val:float = 0.0:
	set(val):
		min_val = val
		update_info()
@export var max_val:float = 2.0:
	set(val):
		max_val = val
		update_info()
		
@export var step:float = 0.2:
	set(val):
		step = val
		update_info()

func _ready() -> void:
	super()
	%bar.obj = g
	update_info()

func update_info():
	if not is_node_ready():
		return
		
	%bar.prop_name = global_prop_name
	%bar.max_val_override = max_val
	%bar.val_per_block = step
	%bar.text = setting_name
	%bar.block_start_offset = Vector2(48, 0)
	
func _input(ev: InputEvent) -> void:
	if not highlighted:
		return
	
	if ev.is_action_pressed("left") or ev.is_action_pressed("right"):
		var new_val:float = g.get(global_prop_name)
		if ev.is_action_pressed("left"):
			new_val -= step
		elif ev.is_action_pressed("right"):
			new_val += step
		new_val = snappedf(clampf(new_val, min_val, max_val), step)
		
		var old_val:float = g.get(global_prop_name)
		if old_val != new_val:
			print(global_prop_name,": ",old_val," -> ",new_val)
			g.set(global_prop_name, new_val)
			val_changed.emit(self, old_val)
			Sound.play("dialog_character_reveal")
		
