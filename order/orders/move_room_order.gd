extends Order

class_name MoveRoomOrder

var from:Room
var to:Room

func get_pretty_name() -> String:
	if from:
		# This is the only Room we can go to
		if from.non_base_connections.size() == 1:
			return "Progress"
			
	return "Move to %s" % to.pretty_name

func _on_executed(_order: Order) -> void:
	if to.can_enter:
		g.party.current_room = to
	else:
		g.party.current_room = null
		g.party.world_room = to
		
	var enter_text:String = "Moved to %s." % to.pretty_name
	Dlg.set_text(enter_text) 
