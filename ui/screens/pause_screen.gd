extends Screen

class_name PauseScreen

func start(deferred:bool=false):
	Sound.play("pause2")
	super(deferred)
	
	
func _on_child_exiting_tree(node: Node) -> void:
	Sound.play("pause2")


func _on_screen_select_selected() -> void:
	var selected_button := %screen_select.selected_node as BaseButton
	if selected_button:
		selected_button.pressed.emit()
func _on_down_exit_pressed() -> void:
	queue_free()


func _on_left_status_pressed() -> void:
	var screen:StatusScreen = g.main.start_screen(load("res://ui/screens/status_screen.tscn"))

func _on_right_settings_pressed() -> void:
	var screen:SettingsScreen = g.main.start_screen(load("res://ui/screens/settings_screen.tscn"))
