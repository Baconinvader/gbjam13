extends Stage

class_name DieStage

var target:Entity

var cause:Object = null

func get_text() -> String:
	var s:String = ""
	match substage:
		1:
			s = "%s was killed!" % [target.pretty_name]
	
	return s


func _on_progressed(_stage: Stage) -> void:
	match substage:
		1:
			target.die(cause)
