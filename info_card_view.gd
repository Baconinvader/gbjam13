extends CardView

class_name InfoCardView


func update_text():
	%cost.text = "LCK: %d" % card.use_cost
	%name.text = card.suit_card_name
	%id.text = "%d" % card.card_id
	%desc.text = "%s" % card.description
	
