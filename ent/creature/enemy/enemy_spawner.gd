extends Entity

class_name EnemySpawner

## If set, show debug information
const DEBUG:bool = false
const DEBUG_TILE_COLOUR:Color = Color(0.0, 1.0, 0.0, 0.6)

## Number of times to pick a tile to try and spawn into
const MAX_SPAWN_ATTEMPTS:int = 5

## Maximum number of Enemies this EnemySpawner can have at any time
@export var max_enemies:int = 3
## Which Enemies can be spawned, and the chance of spawning each
@export var spawn_weights:Dictionary[String,float] = {}:set=_set_spawn_weights
func _set_spawn_weights(val:Dictionary[String,float]):
	spawn_weights_names = []
	spawn_weights_vals = []
	
	spawn_weights = val
	for k:String in spawn_weights:
		var v:float = spawn_weights[k]
		spawn_weights_names.append(k)
		spawn_weights_vals.append(v)

var spawn_weights_names:Array[String] = []
var spawn_weights_vals:Array[float] = []

## Time between spawns
@export var spawn_cooldown:float = 3.0
@export var spawn_cooldown_variance:float = 1.0

## Minimum distance away from the player Enemies must be spawned
@export var min_tiles_from_player:float = 4.0

@export var spawn_bounds_col_shape:CollisionShape2D:set=_set_spawn_bounds_col_shape
func _set_spawn_bounds_col_shape(val:CollisionShape2D):
	if val != spawn_bounds_col_shape:
		spawn_bounds_col_shape = val
		if spawn_bounds_col_shape:
			spawn_bounds_shape = spawn_bounds_col_shape.shape
		else:
			spawn_bounds_shape = null
			
var spawn_bounds_shape:Shape2D:set=_set_spawn_bounds_shape
func _set_spawn_bounds_shape(val:Shape2D):
	spawn_bounds_shape = val
	if room:
		update_shape_tiles()
	
## Array of tiles this EnemySpawner's shape covers
var shape_tiles:Array[Vector2i] = []


## Enemies currently spawned by this EnemySpawner
var enemies:Array[Enemy] = []
	
## Update the tiles this EnemySpawner covers
func update_shape_tiles():
	shape_tiles.clear()
	if not spawn_bounds_col_shape:
		return
	
	var tile_shape:RectangleShape2D = RectangleShape2D.new()
	tile_shape.size = g.TS
	
	var tile_trans:Transform2D
	# Work out which tiles are within the shape using their center points
	var this_trans:Transform2D = spawn_bounds_col_shape.get_transform() * get_transform()
	var r:Rect2 = spawn_bounds_shape.get_rect()
	r.position += this_trans.origin
	for tx:int in range( floori(r.position.x/g.TW), ceili(r.end.x/g.TW) ):
		for ty:int in range( floori(r.position.y/g.TH), ceili(r.end.y/g.TH) ):
			var tp:Vector2 = Vector2( (float(tx)+0.5)*g.TW, (float(ty)+0.5)*g.TH)
			var ptd:PerTileData = room.get_per_tile_data(room.tile_pos(tp))
			if not ptd or ptd.c_solid_layer:
				continue
			
			tile_trans = Transform2D(0.0, tp)
			
			var is_col:bool = spawn_bounds_shape.collide(this_trans, tile_shape, tile_trans)
			if is_col:
				shape_tiles.append(Vector2i(tx,ty) )

func _on_added_to_room(old_room: Room) -> void:
	super(old_room)
	update_shape_tiles()

## Pick an Enemy to spawn and try to spawn it
func try_spawn_enemy() -> bool:
	if enemies.size() >= max_enemies:
		return false
	var rng:RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	var spawn_i:int = rng.rand_weighted(spawn_weights_vals)
	var spawn_name:String = spawn_weights_names[spawn_i]
	return spawn(spawn_name)

## Actually spawn in a new Enemy
func spawn(enemy_name:String) -> bool:
	if enemies.size() >= max_enemies:
		Err.warn("Attempted to spawn new Enemy when enemies count was %d ( >= %d)" % [enemies.size(), max_enemies])
		return false
		
	if not shape_tiles:
		Err.err("No shape tiles for EnemySpawn %s" % self)
		return false
		
		
	var new_enemy:Enemy = Enemy.create_from_name(enemy_name)
		
	var chosen_tp:Vector2i
	var chosen_ptd:PerTileData
	var can_spawn:bool = false
	for i in MAX_SPAWN_ATTEMPTS:
		chosen_tp = shape_tiles.pick_random()
		
		var dist_tiles:float = chosen_tp.distance_to(g.player.current_tile_pos)
		if dist_tiles < min_tiles_from_player:
			continue
		
		chosen_ptd = room.get_per_tile_data(chosen_tp)
		if chosen_ptd.can_entity_pass(new_enemy):
			can_spawn = true
			break
	if not can_spawn:
		new_enemy.queue_free()
		return false
	
	room.add_entity(new_enemy, true, chosen_tp)
	enemies.append(new_enemy)
	new_enemy.tree_exiting.connect( _on_enemy_tree_exiting.bind(new_enemy) )
	Effect.make_effect("diamond_effect", room.pos_from_tile(chosen_tp), null)
	Sound.play("enemy_spawn")
	return true

func _on_enemy_tree_exiting(enemy:Enemy):
	if not enemy in enemies:
		Err.warn("Attempted to remove Enemy %s from EnemySpawner Entity list")
	enemies.erase(enemy)
	
func _ready() -> void:
	start_cooldown()
	
## Start the spawn cooldown timer
func start_cooldown():
	%cooldown.start(spawn_cooldown + randf_range(-spawn_cooldown_variance, spawn_cooldown_variance) )

func _on_cooldown_timeout() -> void:
	try_spawn_enemy()
	start_cooldown()
	
func _draw() -> void:
	if not DEBUG:
		return
		
	var tile_rect:Rect2 = Rect2(0,0,g.TW,g.TH)
	var ptd:PerTileData
	for tp:Vector2i in shape_tiles:
		var real_pos:Vector2 = (Vector2(tp)*g.TS) - position
		tile_rect.position = real_pos
		draw_rect(tile_rect, DEBUG_TILE_COLOUR, true)

func _on_entity_tile_changed(old_tile: Vector2i) -> void:
	super(old_tile)
	update_shape_tiles()
	
