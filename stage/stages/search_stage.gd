extends Stage

class_name SearchStage

var loot_handler:LootHandlerComponent

## If set, overrides default "The party searches" text
var search_text:String = ""

func get_text() -> String:
	var s:String = ""
	match substage:
		1:
			if search_text: s = search_text
			else: s = "The party searches..."
		_:
			s = ""
	return s


func _on_progressed(_stage: Stage) -> void:
	match substage:
		2:
			var item_data:Array[Array] = loot_handler.get_loot() + loot_handler.get_sure_loot()
			for dat:Array in item_data:
				var item_name:String = dat[0]
				var item_amount:int = dat[1]
				#var new_item:Item = Item.from_data(item_name, item_amount)
				mcs("pickup_item", {"item_name":item_name, "amount":item_amount})
		
func should_cancel() -> bool:
	if super(): return true
	if entity.room and entity.room.enemies:
		return true
	return false
