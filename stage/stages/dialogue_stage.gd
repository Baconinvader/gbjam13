extends Stage

class_name DialogueStage


@export_multiline var text:String = ""

@export var dlg_name:String = ""

## Set automatically using text if not set
@export var res:DialogueResource = null

func get_text() -> String:
	return text if substage > 0 else ""

func get_res() -> DialogueResource:
	return res if substage > 0 else null


func _on_started_early(_stage: Stage) -> void:
	if not res:
		if dlg_name:
			res = Dlg.load_dlg_res(dlg_name)
		else:
			res = Dlg.as_res(text)

func _to_string() -> String:
	if not is_instance_valid(self):
		return "-INV-"
		
	var dlg_s:String = name
	if res:
		if res.resource_name:
			dlg_s = res.resource_name.trim_suffix(".dialogue").trim_suffix(".dlg")
			dlg_s += "_%d" % stage_id
			
	var s:String = "Sge:%s(%s/%s/%s/%d)" % [dlg_s, obj, "1" if is_started else "0", "1" if is_finished else "0", substage]
	if parent:
		s += "<- %s_%d" % [parent.stage_name, parent.stage_id]#.trim_prefix("Stage: ")
	return s
