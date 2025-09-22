extends Entity

class_name RestoreEntity

func interact():
	super()
	if not interaction_count:
		super()
		Dlg.restore_health()
	else:
		interaction_count += 1
		Dlg.restore_health()
		
func update_animation():
	super()
	sprite_node.play("default")
	
