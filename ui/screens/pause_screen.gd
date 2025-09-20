extends Screen

class_name PauseScreen

func _on_screen_select_selected() -> void:
	var selected_button := %screen_select.selected_node as BaseButton
	selected_button.pressed.emit()
func _on_down_exit_pressed() -> void:
	queue_free()

func _on_up_deck_manage_pressed() -> void:
	var screen:DeckManageScreen = Screen.create_from_name("deck_manage_screen")
	screen.start()


func _on_left_status_pressed() -> void:
	var screen:StatusScreen = Screen.create_from_name("status_screen")
	screen.start()

func start(deferred:bool=false):
	Sound.play("pause")
	super(deferred)
	
func _on_child_exiting_tree(node: Node) -> void:
	Sound.play("pause")
