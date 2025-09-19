extends CardView

class_name DeckCardView


func update_info():
	super()
	
func update_text():
	super()
	%held_amount.text = "x%d" % [card.deck.cards_dict.get(card.suit_card_name,[]).size() ]
