extends Entity

class_name DeckManagerEntity

func interact():
	super()
	var manage_screen:Screen = g.main.start_screen(load("res://ui/screens/deck_manage_screen.tscn"))
