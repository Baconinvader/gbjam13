extends Screen

class_name StartScreen

func _input(ev: InputEvent) -> void:
	super(ev)
	if current and ev.is_action_pressed("start"):
		Sound.play("button_select")
		g.reset.emit()
		queue_free()
		get_viewport().set_input_as_handled()
