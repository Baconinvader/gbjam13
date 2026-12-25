extends Stage

class_name PickupItemStage

var item_name:String = ""
var amount:int = 1

## Set in _on_started
var dummy_item:Item = null

func _on_started(stage: Stage) -> void:
	dummy_item = Item.from_data(item_name, amount)
	if dummy_item.pre_pickup_dlg_name:
		finish_on_substage = 3
	else:
		finish_on_substage = 2

func get_text() -> String:
	var s:String = ""
	match substage:
		1:
			if dummy_item and dummy_item.pre_pickup_dlg_name:
				s = ""
			else:
				s = get_found_text()
		2:
			if dummy_item and dummy_item.pre_pickup_dlg_name:
				s = get_found_text()
		_:
			s = ""
	return s

func get_found_text() -> String:
	return  "Found %s (%d)" % [dummy_item.pretty_name, amount]

func _on_progressed(_stage: Stage) -> void:
	match substage:
		1:
			
			if dummy_item and dummy_item.pre_pickup_dlg_name and g.party.inventory.can_add_item(dummy_item):
				pass
				Stage.qccs(g.party.inventory.owner, "dialogue", {
					"dlg_name":dummy_item.pre_pickup_dlg_name
				})
			else:
				do_pickup()
	
		2:
			# normal found text applies here when pre_pickup dlg exists
			# Shouldn't run anyway if no pre_pickup dlg
			if dummy_item and dummy_item.pre_pickup_dlg_name:
				do_pickup()

			
func do_pickup():
	Sound.play("item_pickup")
	g.party.inventory.try_add_item_data(item_name, amount)

			
