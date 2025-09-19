extends StatusEffect

class_name FeebleStatusEffect

@export var defence_lower:float = 1.0

func modify_defense(base:float) -> float: 
	return base-defence_lower
