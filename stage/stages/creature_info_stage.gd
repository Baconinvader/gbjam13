extends Stage

class_name CreatureInfoStage

func should_cancel() -> bool:
	if super(): return true
	if not is_instance_valid(obj): return true
	return false

func get_text() -> String:
	var s:String
	
	if substage == 1:
		s = "%s looms" % [creature.entity_name]
	elif substage == 2:
		s = """
Health: %s
		""" % [creature.health]
	else:
		return ""
	
	return s 


func _ready() -> void:
	pass
