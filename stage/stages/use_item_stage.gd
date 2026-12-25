extends Stage

class_name UseItemStage

var item:Item:set=_set_item
func _set_item(val:Item):
	if item:
		finished.disconnect(item._on_use_stage_finished)
	item = val
	if item:
		finished.connect(item._on_use_stage_finished, CONNECT_ONE_SHOT)

func get_text() -> String:
	var s:String = ""
	match substage:
		1:
			s = "%s uses %s" % [creature.pretty_name, item.pretty_name]
		_:
			s = ""
	return s


func _on_progressed(_stage: Stage) -> void:
	match substage:
		2:
			item.use(entity, self)


func _on_finished(_stage:Stage) -> void:
	pass
	# Now handled by signal
	#item.consume(entity)
