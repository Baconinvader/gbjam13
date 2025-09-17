extends Screen

class_name StatusScreen

func _ready() -> void:
	%header.text = "%s" % g.player_combatant.combatant_name
	%deck_size.text = "Max Deck Size:%d\n-%d Used" % [g.player.deck.max_cards, g.player.deck.cards.size()]
	%cards_owned.text = "Cards Owned:%d" % (g.player.deck.cards.size() + g.player.total_deck.cards.size())
