extends Screen

class_name SettingsScreen

func _on_save_loaded(dat:SaveData):
	super(dat)

func _on_tree_exiting() -> void:
	Settings.save_settings()


func _on_settings_list_highlighted_index_set(old_val: int) -> void:
	if %settings_list.highlighted_index == -1:
		%desc.visible = false
		
	%desc.visible = true
	%desc.text = %settings_list.highlighted_control.description
