extends Item

class_name ArmourItem

## Damage resisted from all sources
@export var base_defense:float = 1.0

## Additive modifier for different damage types
@export var type_defense:Dictionary[g.DamageType, float] = {
	g.DamageType.BLUNT: 0,
	g.DamageType.SHARP: 0,
	g.DamageType.ENERGY: 0,
	g.DamageType.FIRE: 0,
	g.DamageType.COLD: 0
}

## When applying resistance to temperature change, multiply this by type_defense[COLD]
@export var temperature_change_defense_mult:float = 0.25

## Damage resisted from a specified source
func get_defense(type:g.DamageType, source:Object=null) -> float:
	return base_defense + type_defense.get(type, 0.0)
	
## Temperature change resisted from source (probably room)
func get_temperature_change_defense(amount:float, source:Object=null):
	var def:float = amount * type_defense.get(g.DamageType.COLD, 0.0) * temperature_change_defense_mult
	return def
	
