extends Control

class_name DetailsView

@onready var world_view_node:WorldView = %world_view
@onready var room_view_node:RoomView = %room_view

func _ready():
	g.main_ready.connect(_on_main_ready)
	
func _on_main_ready():
	setup()
	
func setup():
	g.level_reset.connect(_on_level_reset)
	
func _on_level_reset(old_level:Level):
	if old_level:
		old_level.room_set.disconnect(_on_level_room_set)
		
	g.level.room_set.connect(_on_level_room_set)
	_on_level_room_set(null)
	
func _on_level_room_set(_old_room:Room):
	%room_view.room = g.level.room
	if g.level.room:
		%room_view.visible = true
	else:
		%room_view.visible = false
