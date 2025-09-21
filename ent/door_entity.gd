extends Entity

class_name  Door

## Room that going through this door will take you to
@export var room_name:String
## When player changes room, it will set it's tile_pos to the Node with this name if one exists
@export var room_spawn_marker_name:String

## Number of keys needed to unlock the door
@export var lock_count:int = 1:
	set(val):
		var old_val = val
		lock_count = val
		if old_val > 0 and not lock_count: Sound.play("door_unlock")
		update_player_action()
var locked:bool:
	get: return bool(lock_count)

## Name of item needed to unlock the door
@export var key_item_name:String = "Key"

func interact():
	super()
	if not room_name:
		Err.warn("Door %s has no room name" % self)
		return	
		
	Dlg.try_open_door(self)
	
func update_player_action():
	# Calls check_can_interact
	super()
	if is_node_ready():
		if locked:
			%locks_base.visible = true
		else:
			%locks_base.visible = false
		
		
## Open this door and travel through
func open():
	Sound.play("door_open")
	var travel_room:Room = room.level.room_dict[room_name]
	
	room.level.room = travel_room
	
	travel_room.moved_to.emit(Vector2i.ZERO)
	
	if room_spawn_marker_name:
		var spawn_marker:Node2D = travel_room.misc_node.get_node_or_null(room_spawn_marker_name)
		if not spawn_marker:
			Err.warn("Unable to find spawn marker %s in Room %s" % [spawn_marker, travel_room])
		else:
			g.player.tile_pos = room.tile_pos(spawn_marker.position)
	
func get_save_props() -> Array[String]:
	var props:Array[String] = super()
	props.append_array(["lock_count"])
	return props
	
