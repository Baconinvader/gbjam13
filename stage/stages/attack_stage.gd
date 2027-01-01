extends Stage

class_name AttackStage

var target:Combatant

var attacker:Combatant

## If set -1.0, damage calculated automatically
var amount:float = -1.0

## If set, name of Effect used to on ActorView
var effect_name:String = ""

## Sounds to choose between for take damage stage
var damage_sound_names:Array[String] = [
	"damage1",
	"damage2",
	"damage3"
]

## Optional
var item:Item = null

## If set, cancelling doesn't occur if user obj is null (e.g for consumable items)
var allow_null_obj:bool = false

func should_cancel() -> bool:
	if super():
		return true
	if not allow_null_obj and not is_instance_valid(obj):
		return true
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		return true
	return false

func get_text() -> String:
	var s:String = ""
	match substage:
		1:
			if item:
				s =  "%s deals %d damage to %s using %s" % [attacker.pretty_name, amount, target.pretty_name, item.pretty_name]
			else:
				s = "%s deals %d damage to %s" % [attacker.pretty_name, amount, target.pretty_name]
	
	return s


func _on_progressed(_stage: Stage) -> void:
	match substage:
		1:
			if is_equal_approx(amount, -1.0):
				amount = attacker.calculate_damage_to(target)
				
			var ranged_weapon := item as RangedWeaponItem
			if ranged_weapon:
				ranged_weapon.ammunition -= 1
		2:
			
			var damage_sound_name:String = ""
			if damage_sound_names:
				damage_sound_name = damage_sound_names.pick_random()
			
			var ns:TakeDamageStage = mcs("take_damage", {"target":target, "source":attacker, "damage_sound_name":damage_sound_name, "effect_name":effect_name, "amount":amount})
