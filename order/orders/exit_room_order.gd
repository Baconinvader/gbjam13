extends Order

class_name ExitRoomOrder

func get_pretty_name() -> String:
	return "Exit To World"

func _on_executed(_order: Order) -> void:
	if g.party.current_room != g.party.world_room:
		pass
		
	var is_final:bool = g.party.current_room.is_final
	
	# Backtrack through non-base Rooms
	var nb:Room = g.party.world_room
	while not nb.is_base:
		if is_final:
			nb.explored = true
			
		nb = nb.base_room
	nb.explored = true
	g.level.room = null
	
	# SInce world_room set by level
	g.party.world_room = nb
	
	Sound.play("exit_room")
