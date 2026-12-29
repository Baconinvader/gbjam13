extends Screen

class_name StatusScreen

func _ready() -> void:
	super()
	
	%header.text = "%s: LVL %d" % [g.player_party_member.combatant_name, g.player_party_member.level.level ]
	
	%deck_size.text = "Deck Size:%d/%d" % [g.player.deck.cards.size(), g.player.deck.max_cards]
	%cards_owned.text = "Cards Owned:%d" % (g.player.deck.cards.size() + g.player.total_deck.cards.size())
	%keys.text = "Keys: %d" % g.player.inventory.amount_from_name("Key")
	%money.text = "Money: $%d" % g.player.money
	var lvl_s:String = "Level: %d" % [g.player_party_member.level.level]
	if g.player_party_member.next_level:
		lvl_s += " (%d/%d EXP to next)" % [g.player_party_member.experience, g.player_party_member.next_level.exp_to_get]
	else:
		lvl_s += " (MAX)"
	%level.text = lvl_s 
