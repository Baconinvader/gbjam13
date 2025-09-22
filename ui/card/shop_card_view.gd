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
	var buy_s:String = "%s%d" % [g.CUR, card.buy_cost]
	var shop_s:String = "x%d" % [deck.cards_dict.get(card.suit_card_name,[]).size() ]
	var held_s:String = "Held:\nx%d" % [g.player.total_deck.cards_dict.get(card.suit_card_name,[]).size() ]
	
	%buy_cost.text = buy_s
	%shop_amount.text = shop_s
	%held_amount.text = held_s

func _draw() -> void:
	super()
	
	if card:
		var can_interact:bool = card.can_buy()
		if not can_interact:
			draw_deny()
