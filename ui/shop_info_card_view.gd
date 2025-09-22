extends InfoCardView

func update_text():
	%cost.text = "LUCK: %d" % card.use_cost
	%name.text = card.suit_card_name
	%id.text = "%d" % card.card_id
	%desc.text = "%s" % card.description
	var held_s:String = "Held:\nx%d" % [g.player.total_deck.cards_dict.get(card.suit_card_name,[]).size() ]
	%held_amount.text = held_s
	
