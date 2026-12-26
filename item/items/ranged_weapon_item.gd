extends WeaponItem

class_name RangedWeaponItem

enum AmmoType {
	HANDGUN = 1,
	SMG = 2,
	SHOTGUN = 3
}

@export var ammo_type:AmmoType = AmmoType.HANDGUN

var pretty_ammo_type:get=_get_pretty_ammo_type
func _get_pretty_ammo_type() -> String:
	match ammo_type:
		AmmoType.HANDGUN:
			return "H.G Ammo"
		AmmoType.SMG:
			return "SMG Ammo"
		AmmoType.SHOTGUN:
			return "S.G Ammo"
	return "Ammo"

@export var max_ammunition:int = 10.0

## Starting ammo, set -1 for max
@export var ammunition:int = -1:set=_set_ammunition
func _set_ammunition(val:int):
	var old_val:int = ammunition
	ammunition = val
	if ammunition != old_val:
		details_changed.emit()

@export var max_shots_per_use:int = 1

## Get info to display about ammunition type, count, etc
func get_ammunition_details() -> String:
	var ammo_str:String = "%s: %d/%d (%s per attack)" % [pretty_ammo_type, ammunition, max_ammunition,
	"%d shot" % max_shots_per_use if max_shots_per_use == 1 else "%d shots" % max_shots_per_use]
	return ammo_str

func get_use_priority(user:Entity) -> float:
	var base:float = super(user)
	if base < 0.0: return base
	if ammunition <= 0:
		return -1.0
	return base
	
## Restore some ammunition for this RangedWeaponItem
func restore_ammo(val:int):
	ammunition = mini(ammunition+val, max_ammunition)
	
func add_attack_stages(user:PartyMember, target:Creature, stage:Stage) -> Array[Stage]:
	var stages:Array[Stage] = []
	
	var shot_count:int = mini(ammunition, max_shots_per_use)
	
	# For e.g. GrenadeItem
	var allow_null:bool = true if consume_amount else false
	for i:int in shot_count:
		var ns:Stage = Stage.ms("ranged_attack_stage", {"attacker":user, "target":target
		, "effect_name": effect_frames_name
		, "allow_null_obj":allow_null, "obj":self})# Set obj explicitly as may be done via ChoiceStage
	
		stages.append(ns)
	return stages

func _ready():
	if ammunition == -1:
		ammunition = max_ammunition
		
