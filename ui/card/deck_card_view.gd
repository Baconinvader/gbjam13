extends CardView

class_name DeckCardView


func update_info():
	super()
	
func update_text():
	super()
	%held_amount.text = "Held:\nx%d" % [card.deck.cards_dict.get(card.card_name,[]).size() ]
