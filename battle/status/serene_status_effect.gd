extends StatusEffect

class_name SereneStatusEffect

@export var defence_increase:float = 1.0

func modify_defense(base:float) -> float: 
	return base+defence_increase
