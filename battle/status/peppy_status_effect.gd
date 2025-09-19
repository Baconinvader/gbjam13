extends StatusEffect

class_name PeppyStatusEffect

@export var damage_increase:float = 1.0

func modify_damage(base:float) -> float: 
	return base+damage_increase
