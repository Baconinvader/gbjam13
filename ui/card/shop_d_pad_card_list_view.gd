extends DPadCardListView

class_name ShopDPadCardListView

@export var deck:Deck

## What Card to show in each slot
@export var card_types:Dictionary[Vector2i, String] = {
	Vector2i.UP:"", Vector2i.RIGHT:"", Vector2i.DOWN:"", Vector2i.LEFT:""
}

func get_dir_of_name(card_name:String) -> Vector2i:
	for k:Vector2i in card_types:
		if card_types[k] == card_name:
			return k
	Err.warn("Unable to find card name %s in card_types dict %s" % [card_name, card_types])
	return Vector2i.ZERO

func _ready() -> void:
	# Default to showing first 4 types
	if not [ card_types.values() ].any(func(x:String): return bool(x.length()) ):
		var deck_types:Array[String] = deck.cards_dict.keys()
		var ts:int = deck_types.size()
		if ts >= 1: card_types[Vector2i.UP] = deck_types[0]
		if ts >= 2: card_types[Vector2i.LEFT] = deck_types[1]
		if ts >= 3: card_types[Vector2i.RIGHT] = deck_types[2]
		if ts >= 4: card_types[Vector2i.DOWN] = deck_types[3]
		
	update_cards_to_buy()
		
## Actually buy a Card and move to Player Deck
func buy_card(card:Card):
	g.player.change_money(-card.buy_cost)
	deck.move_card(card, g.player.total_deck)
	card_list.erase(card)
	update_cards_to_buy()
	
## Update card_list with new cards if possible and required
func update_cards_to_buy():
	# Update to gray out/etc
	for remaining_view:CardView in card_view_list:
		remaining_view.update_info()
		
	# See what cards we have currently
	var new_dirs:Array[Vector2] = []
	var new_cards:Array[Card] = []
	for card:Card in card_list:
		var new_dir:Vector2 = Vector2(get_dir_of_name(card.card_name))
		if new_dir:
			new_cards.append(card)
			new_dirs.append(new_dir)
		
	if new_cards.size() != 4:
		for dir:Vector2 in DIRS:
			if not dir in new_dirs:
				var new_card:Card = get_card_for_dir(dir)
				if new_card:
					new_dirs.append(dir)
					new_cards.append(new_card)
	
	card_list = new_cards
	current_dirs = new_dirs
	
func instantiate_new_view() -> CardView:
	var view := super() as ShopCardView
	view.deck = deck 
	return view

# Get first Card in deck that fits the card_type for a specified dir	
func get_card_for_dir(dir:Vector2i) -> Card:
	var card_name:String = card_types[dir]
	var next_card_of_type:Card = deck.cards_dict.get(card_name, [null])[0]
	return next_card_of_type

func _on_card_selected(card: Card) -> void:
	if card.can_buy():
		buy_card(card)
	else:
		pass
		# TODO err sound
	
