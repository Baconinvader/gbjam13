extends Resource

### Damage model to apply when dealing damage,
### modulates damage to tiles/entities
class_name DamageModel

## Type of damage being applied
## can be of multiple types (i.e. bitmask)
enum DamageType {
	NONE=0,
	BLUNT=1,
	SHARP=2,
	EXPLOSION=4,
	FIRE=8,
	PLANT=16
	}

## Value to add to damage (applied after mult)
@export var default_damage_add:float = 0.0

## Value to multiply damage by (applied before add)
@export var default_damage_mult:float = 1.0

## Used to set damage_add_types via strings
@export var damage_add_type_names:Dictionary:set=_set_damage_add_type_names
func _set_damage_add_type_names(val:Dictionary):
	damage_add_types.clear()
	
	damage_add_type_names = val
	for name:String in val.keys():
		var key:DamageType = DamageType.get(name, DamageType.NONE)
		if key == DamageType.NONE:
			Err.err("Invalid DamageType string: \"%s\"" % name)
		var key_val:float = val[name]
		damage_add_types[key] = key_val
		

## Value to add to damage for different damage types
## Overrides default_damage_add (applied after mult)
var damage_add_types:Dictionary = {}


## Used to set damage_mult_types via strings
@export var damage_mult_type_names:Dictionary:set=_set_damage_mult_type_names
func _set_damage_mult_type_names(val:Dictionary):
	damage_mult_types.clear()
	
	damage_mult_type_names = val
	for name:String in val.keys():
		var key:DamageType = DamageType.get(name, DamageType.NONE)
		if key == DamageType.NONE:
			Err.err("Invalid DamageType string: \"%s\"" % name)
		var key_val:float = val[name]
		damage_mult_types[key] = key_val

## Value to multiply damage by for different damage types
## Overrides default_damage_mult (applied before add)
var damage_mult_types:Dictionary = {}

## Get the damage type(s) for a given damage source
func get_damage_types(obj) -> DamageType:
	if not obj:
		return DamageType.NONE
		
	elif obj is DamageType or obj is int:
		return obj
	
	elif obj is EffectPattern:
		if obj is DamageEffectPattern:
			return obj.get_damage_types()
		else:
			var obj_parent = obj.get_parent()
			if obj_parent:
				var parent_types:DamageType = get_damage_types(obj_parent)
				return parent_types
	
	elif obj is Entity:
		var damage_types:DamageType = DamageType.NONE
		damage_types |= obj.get_damage_types()
		
		#if obj is Projectile:
		#	var obj_spawner = obj.spawner
		#	if obj_spawner:
		#		var spawner_types:DamageType = get_damage_types(obj_spawner)
		#		damage_types |= spawner_types
		
		return damage_types
		
	return DamageType.NONE
		
## Modify the damage done by a given object based on it's types
func modify_damage(damage_amount:float, cause:Object) -> float:
	var damage_types:DamageType = get_damage_types(cause)
	
	var new_damage_amount:float = damage_amount
	
	# Apply mult
	var found_type_mult:bool = false
	for damage_type:DamageType in DamageType.values():
		if not (damage_type & damage_types):
			continue
		if damage_type in damage_mult_types:
			var mult:float = damage_mult_types[damage_type]
			new_damage_amount = new_damage_amount*mult
			found_type_mult = true
		
	# Apply add
	var found_type_add:bool = false
	for damage_type:DamageType in DamageType.values():
		if not (damage_type & damage_types):
			continue
		if damage_type in damage_add_types:
			var add:float = damage_add_types[damage_type]
			new_damage_amount = new_damage_amount+add
			found_type_add = true
		
	# Apply defaults
	if not found_type_mult:
		new_damage_amount = (new_damage_amount*default_damage_mult)
	if not found_type_add:
		new_damage_amount = (new_damage_amount+default_damage_add)
	
	return new_damage_amount
	
func _init() -> void:
	damage_add_type_names = damage_add_type_names
	damage_mult_type_names = damage_mult_type_names
