extends DPadCardListView

class_name ShopDPadCardListView

@export var deck:Deck

## What Card to show in each slot
@export var card_types:Dictionary[Vector2i, String] = {
	Vector2i.UP:"", Vector2i.DOWN:"", Vector2i.LEFT:"", Vector2i.RIGHT:""
}

## Actually buy a Card and move to Player Deck
func buy_card(card:Card):
	deck.move_card(card, g.player.total_deck)
	
	var dir:Vector2i = current_dirs.pop_at( card_list.find(card) )
	remove_view(card)
	
	# Add replacement
	current_dirs = current_dirs + [dir]
	var next_card_of_type:Card = deck.cards_dict.get(card.card_name, [null])[0]
	if next_card_of_type:
		card_list += [next_card_of_type]
	

func _on_card_selected(card: Card) -> void:
	if card.can_buy():
		buy_card(card)
	else:
		pass
		# TODO err sound
	
