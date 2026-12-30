extends Creature

class_name Enemy

const ENEMY_BASE_PATH:String = "res://ent/creature/enemy/"

## Set to enable visual navigation debugging
const DEBUG_NAV:bool = false

## Used to create Combatant node at start of battle.
## If not set, use scene path name
@export var combatant_name_override:String = ""
var combatant_name:String:get=_get_combatant_name
func _get_combatant_name() -> String:
	if combatant_name_override:
		return combatant_name_override
		
	var scene_path_name:String = scene_file_path
	var scene_file_name:String = scene_path_name.get_file()
	var scene_name:String = scene_file_name.get_basename()+"_combatant"
	return scene_name

var combatant:Combatant:set=_set_combatant
func _set_combatant(val:Combatant):
	combatant = val
	if combatant:
		pass
		#TODO implement proper
		#if combatant is EnemyCombatant:
		#	win_experience = combatant.win_experience + randf_range(0, combatant.win_experience_variance)
		#	win_money = combatant.win_money + randf_range(0, combatant.win_money_variance)
			
		#else:
		#	Err.warn("Unexpected non-enemy Combatant %s for Enemy %s" % [combatant, self])
	
## Money gained on winning
var win_money:float
## Experience gained on winning
var win_experience:float

@export var move_cooldown:float = 0.0:set=_set_move_cooldown
func _set_move_cooldown(val:float):
	move_cooldown = val
	if is_node_ready():
		%act_timer.wait_time = move_cooldown

## Target to attack
var target:Entity
## Position of target, or where the target is moving to, etc
var target_tile_pos:Vector2i:get=_get_target_tile_pos
func _get_target_tile_pos() -> Vector2i:
	return target.moving_tile_pos
	
## For pathfinding
var next_path_pos:Vector2 
var next_path_tile_pos:Vector2i

@export var max_range_tiles:float = 10.0
## If not set, Enemy will not move to chase target
@export var do_chase_target:bool = true

## If set, Enemies will only move towards last known player position
## if player in LOS
@export var only_chase_on_see:bool = true
## Maximum number of timer timerouts an enemy will continue
## chasing a player after LOS is broken (if only_chase_on_see set)
@export var max_no_see_chase_actions:int = 1
@onready var no_see_chase_actions:int = max_no_see_chase_actions

@onready var nav_node:NavigationAgent2D = $nav
@onready var nav_target_sprite_node:Sprite2D = $nav_target_sprite
@onready var nav_final_target_sprite_node:Sprite2D = $nav_final_sprite

@export var battle_cooldown:float = 5.0

## If not set, Enemy will not pursue target point
## Make false initially to prevent making a beeline for top of map
var chasing_target:bool = false:set=_set_chasing_target
func _set_chasing_target(val:bool):
	chasing_target = val
	if DEBUG_NAV:
		if chasing_target:
			$nav.debug_path_custom_color = Color.RED
		else:
			$nav.debug_path_custom_color = Color.YELLOW

## Whether this Enemy is currently performing an attack
var attacking:bool = false

## Whether the Enemy is currently busy doing something
var doing_action:bool:get=_get_doing_action
func _get_doing_action() -> bool:
	if doing_movement or ending_movement: return true
	if attacking: return true
	return false

func _ready() -> void:
	super()
	target = g.player
	move_cooldown = move_cooldown
	
	if DEBUG_NAV:
		nav_node.debug_enabled = true
		nav_target_sprite_node.visible = true
		nav_final_target_sprite_node.visible = true
	else:
		nav_node.debug_enabled = false
		nav_target_sprite_node.visible = false
		nav_final_target_sprite_node.visible = false
	
	snap_to_nearest_tile()

## Attempt to move towards target
func try_move_towards_target() -> bool:
	###Prof.prof_start("enemy_try_move_towards_target")
	var next_path_dir_v:Vector2 = (next_path_pos - position)
	var next_path_dir:Vector2i = Vector2i.ZERO
	
	var directions_to_try:Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	
	# TODO optimise
	while not directions_to_try.is_empty():
		var best_dir:Vector2i = Vector2i.ZERO
		var best_dot:float = -1000.0
		for dir:Vector2i in directions_to_try:
			var dot_val:float = next_path_dir_v.dot(dir)
			if dot_val > best_dot:
				best_dot = dot_val
				best_dir = dir
		# Ignore target, since try_move_towards_target should only be called if target.moving_tile_pos
		# if more than one tile away. Therefore, target must be moving away in this case,
		# which would free up the tile
		if room.is_in_bounds(tile_pos + best_dir) and can_move_dir(best_dir, [target]):
			next_path_dir = best_dir
			break
		else:
			directions_to_try.erase(best_dir)

	if next_path_dir:
		var do_chase:bool = false
		if not only_chase_on_see:
			do_chase = true
		else:
			if no_see_chase_actions <= max_no_see_chase_actions:
				do_chase = true
		if do_chase:
			facing_dir = next_path_dir
			doing_movement = true
			
			return true

			
	return false
	
func check_can_interact() -> bool:
	var res = super()
	return res
	
func interact():
	super()
	if not g.battle_manager:
		start_battle()
	
func _on_entity_tile_changed(old_tile:Vector2i):
	super(old_tile)
	#if doing_movement:
	#	doing_movement = false
	
	
func can_move_to(move_to_pos:Vector2i, ignore:Array[Entity]=[]) -> bool:
	var res:bool = super(move_to_pos)
	if not res:
		return res
		
	for ent:Entity in room.entities:
		if is_instance_valid(ent) and ent.solid:
			if ent is Creature:
				if move_to_pos == ent.moving_tile_pos and not ent == self:
					return false
				elif move_to_pos == ent.current_tile_pos and not ent == self:
					return false
		
	return true

## Whether or not the target can currently be detected
func can_see_target() -> bool:
	var max_tiles:int = max_range_tiles
	
	
	var res:bool = can_see_entity_quick(target, max_tiles)
	
	return res
	
func update_player_action():
	super()
	update_chasing_target()
	
func _on_collision_res(res:KinematicCollision2D):
	#super(res)
	ending_movement = false
	if res.get_collider() == g.player:
		do_attack_behaviour()
	
## Update whether we are currently chasing the target
func update_chasing_target():
	if not target:
		chasing_target = false
	
	elif do_chase_target and (not only_chase_on_see or can_see_target()):
		chasing_target = true
		no_see_chase_actions = 0

	elif not do_chase_target:
		chasing_target = false
		
## Update the position this Enemy is pathing towards
func update_target_position():
	# Find the player-adjacent node closest to this Enemy, that the Enemy can access
	var target_diff:Vector2i = target.moving_tile_pos - tile_pos# tile_pos
	
	# TODO remove/optimisew
	if target_diff:
		var target_pos:Vector2i

		if absi(target_diff.x) < absi(target_diff.y):
			var target_pos_hor:Vector2i = target.moving_tile_pos + (Vector2i(target_diff.x/absi(target_diff.x), 0) if target_diff.x else Vector2i.ZERO)
			var target_pos_hor_ptd:PerTileData = room.get_per_tile_data(target_pos_hor)
			if target_pos_hor_ptd and target_pos_hor_ptd.can_entity_pass(self):# not target_pos_hor_ptd.c_solid_layer:
				# Horizontal dir
				target_pos = target_pos_hor
			else:
				var target_pos_ver:Vector2i = target.moving_tile_pos + (Vector2i(target_diff.y/absi(target_diff.y), 0) if target_diff.y else Vector2i.ZERO)
				var target_pos_ver_ptd:PerTileData = room.get_per_tile_data(target_pos_ver)
				if target_pos_ver_ptd and target_pos_ver_ptd.can_entity_pass(self):# not target_pos_ver_ptd.c_solid_layer:
					# Vertical dir
					target_pos = target_pos_ver
				else:
					# None
					target_pos = target.moving_tile_pos
		else:
			var target_pos_ver:Vector2i = target.moving_tile_pos + (Vector2i(target_diff.y/absi(target_diff.y), 0) if target_diff.y else Vector2i.ZERO)
			var target_pos_ver_ptd:PerTileData = room.get_per_tile_data(target_pos_ver)
			if target_pos_ver_ptd and target_pos_ver_ptd.can_entity_pass(self):# not target_pos_ver_ptd.c_solid_layer:
				# Vertical dir
				target_pos = target_pos_ver
			else:
				var target_pos_hor:Vector2i = target.moving_tile_pos + (Vector2i(target_diff.x/absi(target_diff.x), 0) if target_diff.x else Vector2i.ZERO)
				var target_pos_hor_ptd:PerTileData = room.get_per_tile_data(target_pos_hor)
				if target_pos_hor_ptd and target_pos_hor_ptd.can_entity_pass(self):# not target_pos_hor_ptd.c_solid_layer:
					# Horizontal dir
					target_pos = target_pos_hor
				else:
					# None
					target_pos = target.moving_tile_pos
		
		#target.old_tile_pos #target.position
		nav_node.target_position = room.pos_from_tile(target_pos)
		
	
	next_path_pos = nav_node.get_next_path_position()

	next_path_tile_pos = next_path_pos/g.TS
	
	
## TODO fix for small timer vals
func _on_act_timer_timeout() -> void:
	do_action()
	

	
## Do next move/attack/whatever action
func do_action():
	if g.main.text_box.visible:
		return
		
	if doing_action:
		Err.warn("Enemy %s attempted to do action while already doing action" % self, 0)
		return

	if not can_see_target():
		no_see_chase_actions += 1
		
	update_chasing_target()
	var done_action:bool = false
	if chasing_target:
		update_target_position()
		
		
		done_action = do_attack_behaviour()
		if not done_action:
			done_action = do_chase_behaviour()
		
	else:
		
		done_action = do_attack_behaviour()

	if done_action:
		doing_action = true
		
	
	
	

## If chasing_target set, attempt to move towards target
## Use to maintain/override chasing behaviour in children
func do_chase_behaviour() -> bool:
	if chasing_target and not ending_movement:
		return try_move_towards_target()
	else:
		return false
		
## If next to target, start battle
## Use to maintain/override attack behaviour in children
func do_attack_behaviour() -> bool:
	if g.main.text_box.visible:
		return false
		
	var target_diff:Vector2i = target.moving_tile_pos - tile_pos
	
	if not do_chase_target:
		facing_dir_i = sign(target_diff)
	
	if target_diff.length() <= 1 and g.time_since_last_battle >= battle_cooldown:
		return start_battle()
	return false
		
## Start the setup for the card RPG battle thing
func start_battle() -> bool:
	attacking = true
	if combatant:
		Err.err("Enemy already had Combatant before starting battle")
	else:
		combatant = Combatant.create_from_name(combatant_name)
		if not combatant:
			Err.err("Failed to create Combatant with name %s" % combatant)
			attacking = false
			return false
	Sound.play("encounter_enemy2")
	do_battle()
	return true
			
## Actually start RPG battle thing
func do_battle():
	pass
	#TODO implement using custom ActorsScreen
	#var battle_screen:BattleScreen = g.main.start_screen(load("res://ui/screens/battle_screen.tscn"))
	#battle_screen.setup_combatants([combatant])
	#g.battle_manager.ended.connect(_on_battle_manager_ended, CONNECT_ONE_SHOT)
	
func _on_battle_manager_ended(winner:String):
	attacking = false
	if winner == "Player":
		Dlg.give_money(win_money)
		Dlg.give_exp(win_experience)
		
		die(g.battle_manager)
	elif winner == "Escape":
		%act_timer.stop()
		%act_timer.start(move_cooldown + 3.0)
		
	
		
		
func _physics_process(delta: float) -> void:
	# Snap can occur here due to ending_movement
	# Which can change tile_pos, but this won't be noticed until next tick
	# So doing_movement set before immediately being cancelled by _on_entity_tile_pos_changed
	# Very much a hack
	var was_ending_movement:bool = ending_movement
	super(delta)
	
	if DEBUG_NAV:
		nav_target_sprite_node.position = next_path_pos - position
		nav_final_target_sprite_node.position = nav_node.target_position - position
		
	# Do action or setup doing action later
	if not is_zero_approx(move_cooldown):
		if doing_action:
			if not %act_timer.is_stopped():
				%act_timer.stop()
		else:
			if %act_timer.is_stopped():
				# Start with move_cooldown as there is a chance act_timer was previously started with a different timer
				%act_timer.start(move_cooldown)
	else:
		if not doing_action and not was_ending_movement:
			do_action()
	#next_path_dir
		

	
## Create a Enemy node from name
static func create_from_name(enemy_name:String) -> Enemy:
	var enemy_path:String = "%s%s.tscn" % [ENEMY_BASE_PATH, enemy_name]
	if not ResourceLoader.exists(enemy_path):
		Err.err("No Enemy found with path %s " % enemy_path)
		return
		
	var enemy_scene:PackedScene = load(enemy_path)
	var enemy_node:Enemy = enemy_scene.instantiate()
	
	return enemy_node


func _on_tile_midpoint_reached():
	# End ending_movement since we are at a tile midpoint and so don't need to get to another midpoint
	if ending_movement:
		ending_movement = false
		
	if doing_movement:
		doing_movement = false
	
	super()
	
	
func _on_added_to_room(old_room:Room):
	super(old_room)
	if old_room:
		old_room.enabled_set.disconnect(_on_room_enabled_set)
	if room:
		if not room.enabled_set.is_connected(_on_room_enabled_set):
			room.enabled_set.connect(_on_room_enabled_set)


func _on_room_enabled_set():
	if room.enabled:
		# Reset movement if required
		doing_movement = false
		ending_movement = false
