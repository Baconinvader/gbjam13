extends Screen

class_name StartScreen

func _on_save_loaded(dat:SaveData):
	super(dat)
	if current:
		Sound.play("button_select")
		queue_free()
		get_viewport().set_input_as_handled()
		#g.reset.emit()

	
		
