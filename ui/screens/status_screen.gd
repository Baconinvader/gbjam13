extends Screen

class_name StatusScreen

func _ready() -> void:
	%header.text = "%s: LVL %d" % [g.player_combatant.combatant_name, g.player_combatant.level.level ]
	
	%deck_size.text = "Deck Size:%d/%d" % [g.player.deck.cards.size(), g.player.deck.max_cards]
	%cards_owned.text = "Cards Owned:%d" % (g.player.deck.cards.size() + g.player.total_deck.cards.size() + g.player.deck.cards.size())
	%keys.text = "Keys: %d" % g.player.inventory.amount_from_name("Key")
	%money.text = "Money: $%d" % g.player.money
	var lvl_s:String = "Level: %d" % [g.player_combatant.level.level]
	if g.player_combatant.next_level:
		lvl_s += " (%d/%d EXP to next)" % [g.player_combatant.experience, g.player_combatant.next_level.exp_to_get]
	else:
		lvl_s += " (MAX)"
	%level.text = lvl_s 
