extends Actor

class_name TestActor

func get_stages() -> Array[Stage]:
	var stages:Array[Stage] = super()
	
	var kwargs:Dictionary[String,Variant] = {"dlg_name":null, "text":"ASDF\nASDF2\nASDF3", "res":null}

	var ns:DialogueStage = Stage.ms("dialogue", kwargs)
	stages.append(ns)
	
	return stages
