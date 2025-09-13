extends Entity

class_name DeckManagerEntity

func interact():
	super()
	var manage_screen:Screen = Screen.create_from_name("deck_manage_screen")
	manage_screen.start()
