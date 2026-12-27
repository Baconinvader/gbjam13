extends Screen

class_name WinScreen

func start(deferred:bool=false):
	super(deferred)
	

func _input(ev: InputEvent) -> void:
	super(ev)
	if current and ev.is_action_pressed("start"):
	#	g.reset.emit()
		
		queue_free()
		get_viewport().set_input_as_handled()
		var start_screen:StartScreen = g.main.start_screen(load("res://ui/screens/start_screen.tscn"))
		
