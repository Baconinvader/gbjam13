extends Screen

class_name GameoverScreen

func start(deferred:bool=false):
	super(deferred)


func _input(ev: InputEvent) -> void:
	super(ev)
	if current and ev.is_action_pressed("start"):
		queue_free()
		get_viewport().set_input_as_handled()
		g.reset.emit()
		
		
		
