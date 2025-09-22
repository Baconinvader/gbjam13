extends SettingsControl

class_name NewGameSettingsControl

func _input(ev: InputEvent) -> void:
	if not highlighted:
		return
		
	if ev.is_action_pressed("a"):
		g.reset.emit()
		g.save_loaded.emit(null)
		#Save.save_to_file(save_name)
		Sound.play("button_select")
