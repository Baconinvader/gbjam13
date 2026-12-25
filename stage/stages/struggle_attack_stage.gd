extends AttackStage

class_name StruggleAttackStage


func get_text() -> String:
	var s:String = ""
	match substage:
		1:
			s = "%s has nothing to attack with!" % [attacker.pretty_name]
		2:
			s = "%s flails wildly and does %d damage to %s"  % [attacker.pretty_name, amount, target.pretty_name]
	return s
	
func _on_progressed(_stage: Stage) -> void:
	
	match substage:
		3:
			var damage_sound_name:String = ""
			if damage_sound_names:
				damage_sound_name = damage_sound_names.pick_random()
			
			mcs("take_damage", {"target":target, "source":attacker, "damage_sound_name":damage_sound_name, "effect_name":"damage_effect", "amount":amount})
