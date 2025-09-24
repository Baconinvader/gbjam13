extends Creature

class_name Cat


func _ready() -> void:
	super()
	Dlg.cat_convo_ended.connect(_on_cat_convo_ended)
	
func update_player_action():
	if g.player:
		facing_tile_pos = g.player.current_tile_pos
	
func interact():
	super()
	var last_convo:String = g.last_cat_convo
	match last_convo:
		"", "intro":
			Dlg.talk_to_cat("intro") 

func _on_cat_convo_ended(last_convo:String):
	match last_convo:
		"intro":
			if can_move_dir(Vector2i.LEFT):
				facing_dir_i = Vector2i.LEFT
				doing_movement = true
				
	can_interact = check_can_interact()
			
func _on_collision_res(res:KinematicCollision2D):
	super(res)
	doing_movement = false
