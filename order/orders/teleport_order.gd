extends Order

class_name TeleportOrder

var room:Room

func get_pretty_name() -> String:
	return "Go To %s" % room.pretty_name

func get_preferred_view_slot() -> int:
	return 8

func _on_executed(_order: Order) -> void:
	g.party.world_room = room
