extends Order

class_name MoveOrder

@export var dir:Vector2i = Vector2i.UP

func get_pretty_name() -> String:
	return "Move %s" % get_dir_string()

func get_dir_string() -> String:
	match dir:
		Vector2i.UP:
			return "Up"
		Vector2i.DOWN:
			return "Down"
		Vector2i.LEFT:
			return "Left"
		Vector2i.RIGHT:
			return "Right"
		_:
			return str(dir)

func get_preferred_view_slot() -> int:
	match dir:
		Vector2i.UP:
			return 1
		Vector2i.DOWN:
			return 7
		Vector2i.LEFT:
			return 3
		Vector2i.RIGHT:
			return 5
		_:
			return -1

func _on_executed(_order: Order) -> void:
	var con:Room = g.party.world_room.connections.get(dir)
	if not con:
		return
		
	g.party.world_room = con
