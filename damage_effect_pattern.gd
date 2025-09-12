extends EffectPattern

class_name DamageEffectPattern

## The default damage type to return from get_damage_types()
@export var default_damage_type:DamageModel.DamageType = DamageModel.DamageType.BLUNT
## The damage type(s) this Entity uses, override as required
## NOT a getter for default_damage_type
func get_damage_types() -> DamageModel.DamageType:
	return default_damage_type

func apply_to_tile(tp:Vector2i, pi:Vector2i):
	var damage_val:float = val(pi)
	if not damage_val:
		return
	
	g.room.damage_tile_and_entities(tp, damage_val, self)
	Effect.make_tile_effect("explosion",tp)
	
