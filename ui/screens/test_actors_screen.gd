extends ActorsScreen

class_name TestActorsScreen

func _ready() -> void:
	super()

	var ta:TestActor = preload("res://actors/test_actor.tscn").instantiate()
	ta.actor_name = "Test Actor 1"
	var ta2:TestActor = preload("res://actors/test_actor.tscn").instantiate()
	ta2.actor_name = "Test Actor 2"
	actors = [ta, ta2]
	
	Dlg.set_text("ASDF", true)
	#g.stage_manager.get_new_stages()
	
	
	
