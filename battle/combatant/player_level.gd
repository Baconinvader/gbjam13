extends Resource

class_name PlayerLevel

## Actual level number
@export_range(0, 20, 1.0) var level:int = 1

## Amount to increase max_health by
@export_range(0, 10, 1.0) var max_health_inc:int = 1

## Amount to increase deck size by
@export_range(0, 20, 1.0) var max_deck_size_inc:int = 1

## Amount needed (from last level) to get this level
@export_range(0, 100, 1.0) var exp_to_get:float = 10

## Make this this new level the Player has reached
func apply():
	g.player_party_member.level = self
	g.player_party_member.experience -= exp_to_get
	
	g.player_party_member.max_health += max_health_inc
	g.player_party_member.health = g.player_party_member.max_health
	

## Make this the new level by summing up from all previous levels
func set_as_current():
	g.player_party_member.max_health = 0

	for i in level:
		if i == 0:
			continue
		var prev_level:PlayerLevel = g.player_party_member.player_levels_dict[i]
		prev_level.apply()
	apply()
	
	g.player_party_member.experience = 0
	
	
