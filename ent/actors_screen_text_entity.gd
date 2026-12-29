extends Entity

class_name ActorsScreenTestEntity

func interact():
	super()
	var actors_screen:ActorsScreen = g.main.start_screen(load("res://ui/screens/test_actors_screen.tscn"))
