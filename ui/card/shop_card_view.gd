extends CardView

class_name ShopCardView

## Deck used by Shop
var deck:Deck:
	get: return card.deck if card else null

func update_info():
	super()
	if card and not card.can_buy():
		#TODO add
		pass

func update_text():
	super()
	%buy_cost.text = "%s%d" % [g.CUR, card.buy_cost]
	%shop_amount.text = "x%d" % [deck.cards_dict.get(card.card_name,[]).size() ]
	%held_amount.text = "Held:\nx%d" % [g.player.total_deck.cards_dict.get(card.card_name,[]).size() ]

func _draw() -> void:
	super()
	
	if card:
		var can_interact:bool = card.can_buy()
		if not can_interact:
			draw_deny()
