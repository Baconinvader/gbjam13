extends DeckView

class_name BattleDeckView


func update_details():
	%details.text = "%d\n  /\n    %d" % [ deck.available_cards.size(), deck.cards.size()]
