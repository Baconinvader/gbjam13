extends Stage

class_name AmmoRestoreStage

var item:Item

var amount:float = 0.0

## Amount actually restored
var real_amount:float = 0.0

func get_text() -> String:
	var s:String = ""
	match substage:
		2:
			s = "%s adds %d to the ammo of %s" % [item.equipper, real_amount, item.pretty_name]
	
	return s


func _on_progressed(_stage: Stage) -> void:
	match substage:
		1:
			var old_ammo:float = item.ammunition
			item.restore_ammo(amount)
			var diff = item.ammunition - old_ammo
			real_amount = diff
			
