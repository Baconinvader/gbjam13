extends Resource

class_name PlayerLevel

## Actual level number
@export_range(0, 20, 1.0) var level:int = 1

## Amount to increase max_health by
@export_range(0, 5, 1.0) var max_health_inc:int = 1

## Amount to increase max_luck by
@export_range(0, 5, 1.0) var max_luck_inc:int = 1

## Amount to increase deck size by
@export_range(0, 10, 1.0) var max_deck_size_inc:int = 1

## Amount needed (from last level) to get this level
@export_range(0, 100, 1.0) var exp_to_get:float = 10

## Make this this new level the Player has reached
func apply():
	g.player_combatant.level = self
	g.player_combatant.experience -= exp_to_get
	
	g.player_combatant.max_health += max_health_inc
	g.player_combatant.health = g.player_combatant.max_health
	
	g.player_combatant.max_luck += max_luck_inc
	g.player.deck.max_cards += max_deck_size_inc
	
