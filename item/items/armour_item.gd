extends Item

class_name ArmourItem

## Damage resisted from all sources
@export var base_defence:float = 1.0

## Additive modifier for different damage types
@export var type_defence:Dictionary[g.DamageType, float] = {
	g.DamageType.BLUNT: 0,
	g.DamageType.SHARP: 0,
	g.DamageType.ENERGY: 0,
	g.DamageType.FIRE: 0,
	g.DamageType.COLD: 0
}

## When applying resistance to temperature change, multiply this by type_defence[COLD]
@export var temperature_change_defence_mult:float = 0.25

## Damage resisted from a specified source
func get_defence(type:g.DamageType, source:Object=null) -> float:
	return base_defence + type_defence.get(type, 0.0)
	
## Temperature change resisted from source (probably room)
func get_temperature_change_defence(amount:float, source:Object=null):
	var def:float = amount * type_defence.get(g.DamageType.COLD, 0.0) * temperature_change_defence_mult
	return def
	
