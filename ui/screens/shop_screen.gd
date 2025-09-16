extends Screen

class_name ShopScreen

@export var deck:Deck:set=_set_deck
func _set_deck(val:Deck):
	deck = val
	%card_list.deck = deck
