extends Stage

class_name HealStage

var target:Entity

var amount:float = 0.0

## Amount actually recovered
var real_amount:float = 0.0

func get_text() -> String:
	var s:String = ""
	match substage:
		2:
			s = "%s heals %d damage" % [target.pretty_name, real_amount]
	
	return s


func _on_progressed(_stage: Stage) -> void:
	match substage:
		1:
			var old_heath:float = target.health
			target.heal(amount, "heal_effect")
			Sound.play("heal")
			var diff = target.health - old_heath
			real_amount = diff
			
