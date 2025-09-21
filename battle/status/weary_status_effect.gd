extends StatusEffect

class_name WearyStatusEffect

@export var pause_chance_mult:float = 0.334 # Basically 1/3

func update_turns():
	super()
	

func modify_accuracy(base:float) -> float: 
	var pause_chance:float = pause_chance_mult*level
	return super(base)*(1.0-pause_chance)
