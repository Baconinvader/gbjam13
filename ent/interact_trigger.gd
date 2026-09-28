extends Trigger

class_name InteractTrigger

## Entity to call
@export var interact_entity:Entity = null


func scan_tiles():
	tile_pos = interact_entity.tile_pos
	if interact_entity.name == "sign_bridge":
		pass
	super()
	#print(g.player.tile_pos," ", triggerers, ": ",shape_tiles)
	
func update_player_action():
	super()
	# TODO remove later on
	if not is_instance_valid(interact_entity):
		queue_free()
		return
		
	
	

func _on_triggered(_trigger: Trigger, _triggerer: Entity, _first_trigger: bool, _first_turn_trigger: bool) -> void:
	if not interact_entity:
		Err.warn("No connected interact_entity for InteractTrigger %s" % self)
	
	if interact_entity.can_interact and not g.battle_manager:# and not g.text_box.visible:
		interact_entity.interact()
		get_viewport().set_input_as_handled()
	
func _on_entity_tile_changed(old_tile: Vector2i) -> void:
	super(old_tile)
