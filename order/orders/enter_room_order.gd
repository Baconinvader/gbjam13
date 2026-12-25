extends Order

class_name EnterRoomOrder

## If null, set to g.party.world_room automatically
var enter_room:Room = null

func get_pretty_name() -> String:
	var e_room:Room = enter_room if enter_room else g.party.world_room
	return "Enter %s" % e_room.pretty_name

func _on_executed(_order: Order) -> void:
	if not enter_room:
		enter_room = g.party.world_room
	g.party.current_room = enter_room
	Sound.play("enter_room")
	var enter_text:String = "Entered %s." % enter_room.pretty_name
	Dlg.queue_text(enter_text) 
