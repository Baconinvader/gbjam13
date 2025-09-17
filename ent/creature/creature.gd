extends Entity

class_name Creature

## How many tiles can be moved per second
@export var move_speed_tiles:float = 3

## If true, will continue moving until new tile set
@export var force_tile_move:bool = true

## The tile being moved to, if any
var moving_tile_pos:Vector2i = Vector2i(-1,-1)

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
	elif not doing_movement and val:
		moving_tile_pos = current_tile_pos + facing_dir_i
	doing_movement = val
	

## Used by force_tile_move
var ending_movement:bool = false

func _physics_process(delta: float) -> void:
	super(delta)
	var vel:Vector2 = Vector2.ZERO
	if doing_movement:
		vel = (facing_dir*move_speed_tiles)*g.TS
	elif ending_movement:
		vel = (facing_dir*move_speed_tiles)*g.TS
	
	var res:KinematicCollision2D = move_and_collide(vel*delta)
	

	if res:
		_on_collision_res(res)

## Called whenever Creature collision occurs.
## Not called by signal
func _on_collision_res(res:KinematicCollision2D):
	if force_tile_move:
		snap_to_nearest_tile()
	ending_movement = false
		
	
func _on_entity_tile_changed(old_tile: Vector2i) -> void:
	super(old_tile)
	moving_tile_pos = current_tile_pos
	if ending_movement:
		snap_to_nearest_tile()
		ending_movement = false

		
		
func snap_to_nearest_tile():
	var tp = round(tile_marker_pos*g.I_TS)*g.TS
	var adj_tiles:Array[Vector2] = [tp, tp+(Vector2.UP*g.TS), tp+(Vector2.DOWN*g.TS), tp+(Vector2.LEFT*g.TS), tp+(Vector2.RIGHT*g.TS) ]
	var min_dist_squared:float = 9999.0
	var min_i:int = 0
	for i in adj_tiles.size():
		var check_tp:Vector2 = adj_tiles[i]
		if tile_marker_pos.distance_squared_to(check_tp) < min_dist_squared:
			min_dist_squared = tile_marker_pos.distance_squared_to(check_tp)
			min_i = i
			
	tile_marker_pos = adj_tiles[min_i]

	#match facing_dir_i:
	#	Vector2i.DOWN, Vector2i.RIGHT:
	#		tile_pos = tile_pos
	#	_:
	#		tile_pos = old_tile_pos
