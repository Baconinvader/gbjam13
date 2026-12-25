extends Entity

class_name Creature

## Base value used in calculate_damage_to, if not overridden
@export var base_damage:float = 1.0
## Base damage type used in calculate_damage_to, if not overriden
@export var base_damage_type:g.DamageType = g.DamageType.SHARP

## How many tiles can be moved per second
@export var move_speed_tiles:float = 3

## If true, will continue moving until new tile set
@export var force_tile_move:bool = true

## Used to try and automatically load SpriteFrames for a creature
@export var base_sprite_path:String = "res://res/gfx/ent/"

## If set, overrides attempted SpriteFrames loading from base_sprite_path
@export var sprite_override:SpriteFrames = null

## The tile being moved to, if any
var moving_tile_pos:Vector2i = Vector2i(-1,-1)

## Used to keep track of movement animations even when they aren't being played
var last_move_frame:int = 0
var last_move_frame_progress:float = 0.0

## Item this Creature currently has equipped, if any
## Don't set via Creature, instead use Item.equip/unequip
var equipped_item:Item = null:set=_set_equipped_item
func _set_equipped_item(val:Item):
	if equipped_item:
		equipped_item.used.disconnect(_on_equipped_item_used)
		equipped_item.use_ended.disconnect(_on_equipped_item_use_ended)
		equipped_item.use_cancelled.disconnect(_on_equipped_item_use_cancelled)
	var old_val:Item = equipped_item
	equipped_item = val
	equipped_item_changed.emit(old_val)
	if equipped_item:
		equipped_item.used.connect(_on_equipped_item_used)
		equipped_item.use_ended.connect(_on_equipped_item_use_ended)
		equipped_item.use_cancelled.connect(_on_equipped_item_use_cancelled)
	
func _set_facing_dir(val:Vector2):
	var old_val:Vector2 = facing_dir
	if old_val != val:
		if doing_movement:
			pass
		
	super(val)
	
func _on_equipped_item_used(_item:Item):
	pass

func _on_equipped_item_use_ended(_item:Item, _user:Creature):
	pass
	
func _on_equipped_item_use_cancelled(_item:Item, _user:Creature):
	pass

func _on_equipped_item_changed(old_item: Item) -> void:
	pass
	
## Emitted when equipped item set
signal equipped_item_changed(old_item:Item)

## Whether this Creature is currently trying to move
var doing_movement:bool = false:set=_set_doing_movement
func _set_doing_movement(val:bool):
	if doing_movement and not val:
		if force_tile_move:
			ending_movement = true
		update_animation()
	elif not doing_movement and val:
		moving_tile_pos = current_tile_pos + facing_dir_i
		update_animation()
	#if self is Enemy:
	#	Err.warn("dm: %s -> %s" % [doing_movement, val] )
	doing_movement = val
	

## Used by force_tile_move
var ending_movement:bool = false:set=_set_ending_movement
func _set_ending_movement(val:bool):
	var old_val:bool = ending_movement
	#if self is Enemy:
	#	Err.warn("em: %s -> %s" % [ending_movement, val] )
	ending_movement = val
	if old_val != ending_movement:
		update_animation()
		if old_val and not ending_movement:
			var old_facing_dir:Vector2 = facing_dir
			if old_facing_dir != facing_dir:
				snap_to_nearest_tile()
				

func get_sprite_frames() -> SpriteFrames:
	if sprite_override:
		return sprite_override
		
	var scene_path_name:String = scene_file_path
	var scene_file_name:String = scene_path_name.get_file()
	var scene_name:String = scene_file_name.get_basename()
		
	var frames_path:String = "%s%s_frames.tres" % [base_sprite_path, scene_name]
	if not ResourceLoader.exists(frames_path):
		Err.err("Unable to find Creature frames at \"%s\" for Creature %s" % [frames_path, self], 0)
		return preload("res://res/gfx/ent/enemy/ghost_enemy_frames.tres")
	return load(frames_path)
	
func update_animation():
	super()
	var anim_name:String
	match facing_dir_i:
		Vector2i.UP: anim_name = "up"
		Vector2i.DOWN: anim_name = "down"
		Vector2i.LEFT: anim_name = "left"
		Vector2i.RIGHT: anim_name = "right"
		_: anim_name = "default"
	
	
	var old_anim_name:String = sprite_node.animation
	if sprite_node.is_playing() and old_anim_name == anim_name:
		last_move_frame = sprite_node.frame
		last_move_frame_progress = sprite_node.frame_progress

	if doing_movement or ending_movement:
		sprite_node.play(anim_name)
		if old_anim_name != anim_name:
			sprite_node.frame = last_move_frame
			sprite_node.frame_progress = last_move_frame_progress
	else:
		if sprite_node.is_playing():
			sprite_node.stop()
			%last_move_frame_reset_timer.start()
		sprite_node.animation = anim_name
		
		

func _ready() -> void:
	super()
	if sprite_node:
		
		sprite_node.sprite_frames = get_sprite_frames()
		
		if static_sprite_node and sprite_node.sprite_frames:
			static_sprite_node.queue_free()
			static_sprite_node = null
	

## Tries to set doing_movement to true
func try_do_movement() -> bool:
	if force_tile_move:
		var move_test:Vector2 = (facing_dir)*g.TS*0.5
		var res:KinematicCollision2D = move_and_collide(move_test, true)
		if not res:
			doing_movement = true
			return true
		else:
			update_animation()
		doing_movement = false
		return false
	else:
		doing_movement = true
		return true
		

func _physics_process(delta: float) -> void:
	delta = minf(delta, 0.5)
	super(delta)
	var vel:Vector2 = Vector2.ZERO
	if doing_movement:
		vel = (facing_dir*move_speed_tiles)*g.TS
	elif ending_movement:
		vel = (facing_dir*move_speed_tiles)*g.TS
	
	var original_pos:Vector2 = position
	var res:KinematicCollision2D = move_and_collide(vel*delta)
	if res:
		# Hack to avoid collision when switching rooms
		if res.get_collider() is TileMapLayer and res.get_collider() != room.tiles:
			set_deferred("position", original_pos)
		else:
			_on_collision_res(res)
			
	else:

		var tile_center:Vector2 = room.pos_from_tile(tile_pos)
		var diff_old:Vector2 = (original_pos + %tile_marker.position) - tile_center
		var diff_new:Vector2 = tile_marker_pos - tile_center
		if sign(diff_old) != sign(diff_new):
			_on_tile_midpoint_reached()
				
## Called wheneverthe creature passes through the center of it's current tile
## NOT called via signal
func _on_tile_midpoint_reached():
	ending_movement = false

## Called whenever Creature collision occurs.
## Not called by signal
func _on_collision_res(_res:KinematicCollision2D):
	if force_tile_move:
		snap_to_nearest_tile()
		
	if ending_movement:
		ending_movement = false
	elif doing_movement:
		doing_movement = false
	
		
func check_can_interact() -> bool:
	if not super(): return false
	if doing_movement or ending_movement: return false
	return true
	
func _on_entity_tile_changed(old_tile: Vector2i) -> void:
	super(old_tile)
	moving_tile_pos = current_tile_pos
	

		
		
func snap_to_nearest_tile():
	var tp = floor(tile_marker_pos*g.I_TS)*g.TS
	var adj_tiles:Array[Vector2] = [tp, tp+(Vector2.UP*g.TS), tp+(Vector2.DOWN*g.TS), tp+(Vector2.LEFT*g.TS), tp+(Vector2.RIGHT*g.TS) ]
	var min_dist_squared:float = 9999.0
	var min_i:int = 0
	for i in adj_tiles.size():
		var check_tp:Vector2 = adj_tiles[i] + (g.TS*0.5)
		if tile_marker_pos.distance_squared_to(check_tp) < min_dist_squared:
			min_dist_squared = tile_marker_pos.distance_squared_to(check_tp)
			min_i = i
			
	tile_marker_pos = adj_tiles[min_i]  + (g.TS*0.5)
	#match facing_dir_i:
	#	Vector2i.DOWN, Vector2i.RIGHT:
	#		tile_pos = tile_pos
	#	_:
	#		tile_pos = old_tile_pos
	
## Snap to the tile currently being moved to
## If force not set, will only snap if we are within the tile already and haven't gone past center
func snap_to_moving_tile(force:bool=false):
	if not force:
		var diff:Vector2 = room.pos_from_tile(tile_pos) - tile_marker_pos
		var diff_dir = diff*facing_dir
		# Include epsilon
		if diff_dir.x < (g.TW*0.5 + 0.0001) and (diff_dir.x > 0 or is_zero_approx(diff_dir.x)) and \
		 diff_dir.y < (g.TH*0.5+ 0.0001) and (diff_dir.y > 0 or is_zero_approx(diff_dir.y)):
			pass
		else:
			return
	tile_marker_pos = room.pos_from_tile(tile_pos)# + facing_dir_i)
	
func interact():
	super()
	facing_tile_pos = g.player.current_tile_pos


func _on_last_move_frame_reset_timer_timeout() -> void:
	if not sprite_node.is_playing():
		sprite_node.frame = 0
		last_move_frame = 0
		last_move_frame_progress = 0
