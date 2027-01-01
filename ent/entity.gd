extends CharacterBody2D

class_name Entity

const ENTITY_BASE_PATH:String = "res://ent/"

## If set, $sprite/$static_sprite will be queued for deletion in _ready,
## if they have no texture
@export var remove_unused_sprite:bool = true
## Set in _ready
var sprite_node:AnimatedSprite2D
var static_sprite_node:Sprite2D

@export var entity_name:String = "Entity"

## Display name for Entity
var pretty_name:String:get=_get_pretty_name
func _get_pretty_name() -> String:
	return get_pretty_name()
	
## Override as required
func get_pretty_name() -> String:
	return entity_name.capitalize()


@export_category("Actor")

## EntityActor associated with this Entity, if any.
## (Assume we can only have one for now)
## Set via EntityActor
var actor:EntityActor = null

## Typed version of actor
var combatant:Combatant:
	get:
		return actor as Combatant if actor is Combatant else null
		
## Whether this Entity is considerd solid
@export var solid:bool=true

## Whether this Entity can be interacted with
@export var interactable:bool = false:set=_set_interactable
func _set_interactable(val:bool):
	interactable = val
	if interactable and not interact_trigger:
		if room and room.is_node_ready():
			create_interact_trigger()
	elif not interactable and interact_trigger:
		interact_trigger.queue_free()
		interact_trigger = null
		
## If set, text that is displayed when interaction occurs
@export_multiline var interact_text:String = ""
@export var interact_dlg_resource:DialogueResource = null
		
## Trigger used for player interaction, created when interactable set
var interact_trigger:InteractTrigger = null

## If interactable set, determines whether interaction can occur
var can_interact:bool = false:set=_set_can_interact
func _set_can_interact(val:bool):
	can_interact = val
	if interact_trigger:
		if can_interact:
			interact_trigger.enabled = true
			interact_trigger.visible = true
		else:
			interact_trigger.enabled = false
			interact_trigger.visible = false

func create_interact_trigger() -> InteractTrigger:
	if interact_trigger:
		Err.warn("Interact trigger already exists for Entity %s" % self)
		return
	interact_trigger = load("res://ent/interact_trigger.tscn").instantiate()
	interact_trigger.interact_entity = self
	interact_trigger.name = "int_trig_%s_%d" % [entity_name, entity_id]
	interact_trigger.triggerers_changed.connect(_on_interact_trigger_triggerers_changed)
	
	if room and room.is_node_ready():
		room.add_entity(interact_trigger, true, tile_pos)
		#interact_trigger.tile_pos = tile_pos
	else:
		Err.warn("Room invalid when creating interact trigger for Entity %s" % self)
	
	# Update enable/visible
	can_interact = can_interact
	return interact_trigger

## Whether or not to show drop shadow when ground mode is not GroundMode.GROUNDED
@export var show_drop_shadow:bool = true:set=_set_show_drop_shadow
func _set_show_drop_shadow(val:bool):
	show_drop_shadow = val
	if not is_node_ready():
		return
	
	if show_drop_shadow:
		if not drop_shadow_node:
			add_drop_shadow()
	else:
		if drop_shadow_node:
			drop_shadow_node.queue_free()
			drop_shadow_node = null
	
var drop_shadow_node:Sprite2D = null
func add_drop_shadow() -> Sprite2D:
	if drop_shadow_node:
		Err.warn("Tried to create drop_shadow for Entity %s, but it already had one (%s)" % [self, drop_shadow_node])
		return
		
	if not show_drop_shadow:
		Err.warn("Tried to create drop shadow for Entity %s, but show_drop_shadow was set to false")
		return
	
	drop_shadow_node = Sprite2D.new()
	drop_shadow_node.name = "drop_shadow"
	drop_shadow_node.texture = preload("res://res/gfx/ent/drop_shadow.tres")
	
	var child_index:int = 0
	if sprite_node:
		child_index = sprite_node.get_index()
	elif static_sprite_node:
		child_index = static_sprite_node.get_index()
	
	add_child(drop_shadow_node)
	move_child(drop_shadow_node, child_index)
	
	return drop_shadow_node
	
## Initial pixel offset of sprite
var base_sprite_offset:Vector2
## Initial pixel offset of static_sprite
var base_static_sprite_offset:Vector2
	

## Emitted when a stat (e.g. max health) changed
signal stat_changed(stat_name:String, old_val:float)

## Emitted when a MoveAction occurs
signal moved_tile(old_tile_pos:Vector2i)

## Emitted when add_entity called in Room
signal added_to_room(old_room:Room)



## Tile this Entity was on last tick
var last_tile_pos:Vector2i = Vector2i.ZERO
## Tile this Entity was on before the current tile
var old_tile_pos:Vector2i = Vector2i.ZERO
## Emitted whenever the Entity tile changes
signal tile_changed(old_tile:Vector2i)

## Emitted when another Entity touches this Entity
signal touched(by_entity:Entity)

## Emitted when start_die method called
signal start_died(entity:Entity, cause:Object)

## Emitted when die method called
signal died(entity:Entity, cause:Object)

## Internal health system used if EntityActor not set
@export var _max_health:float = -1.0
## Max health of Entity, set to -1 for no health system
var max_health:float = -1.0:get=_get_max_health,set=_set_max_health
func _get_max_health() -> float:
	return combatant.max_health if combatant else _max_health
func _set_max_health(val:float):
	if combatant:
		combatant.health = val
	else:
		var old_val:float = max_health
		max_health = val
		stat_changed.emit("max_health", old_val)

## Internal health system used if EntityActor not set
@export var _base_defence:float = 0.0

var base_defence:float:get=_get_base_defence,set=_set_base_defence
func _get_base_defence() -> float:
	if combatant:
		return combatant.base_defence
	else:
		return _base_defence
func _set_base_defence(val:float):
	if combatant:
		combatant.base_defence = val
	else:
		_base_defence = val

var defence:float:get=_get_defence
func _get_defence() -> float:
	if combatant:
		return combatant.defence
	else:
		return base_defence
	
## Last thing to damage this Entity
var last_damage_source:Object = null

## Internal health system used if EntityActor not set
var _health:float = -1.0
var health:float = max_health:get=_get_health,set=_set_health
func _get_health() -> float:
	return combatant.health if combatant else _health
func _set_health(val:float):
	if combatant:
		combatant.health = val
	else:
		_health = clampf(val, 0.0, max_health)
		if has_health:
			if _health <= 0:
				start_die_action()
			
## Create a new DieAction if turn manager has a current_action
## Otherwise, call start_die directly
## TODO make work with BV
func start_die_action(do_override_cause:bool=false, override_cause:Object=null):
	#var last_action:Action = turn_manager.current_action
	#if last_action:
	#	var die_action_kwargs:Dictionary = {"dying_entity":self, "cause":last_damage_source}
	#	var die_action:DieAction = turn_manager.make_action("DieAction", die_action_kwargs)
	#	last_action.add_after(die_action)
	#else:
	var cause:Object = last_damage_source
	if do_override_cause:
		cause = override_cause
	
	# Prevent an invalid instance from being passed
	# Done here and start_die separately as passing invalid instance here
	# still causes an error
	if not is_instance_valid(cause):
		if cause:
			Err.warn("%s.start_die called with invalid cause" % self)
		cause = null
	
	start_die(cause)
				
## Whether this Entity has started dying, set in start_die
## Use this over is_alive in cases where max_health <= 0.0
var is_dead:bool = false
## Set in start_die
var death_cause:Object = null
## If set, start_die() will call die() immediately
## Set to false to override calling die(), while still calling super().start_die()
@export var die_immediately:bool = true
			
var alive:bool:get=_get_alive
func _get_alive() -> bool:
	if health > 0:
		return true
	else:
		return false
			
			
## Whether this Entity has a health system
var has_health:bool:get=_get_has_health
func _get_has_health() -> bool:
	if max_health == -1:
		return false
	else:
		return true


## Sounds to choose between when movement occurs, if any
@export var move_sound_names:Array[String] = []
@export var damage_sound_name:String = "damage"
@export var destroy_sound_name:String = ""

## The default damage type to return from get_damage_types()
@export var default_damage_type:DamageModel.DamageType = DamageModel.DamageType.BLUNT
## The damage type(s) this Entity uses, override as required
## NOT a getter for default_damage_type
func get_damage_types() -> DamageModel.DamageType:
	return default_damage_type
@export var damage_model:DamageModel

## Time taken for the damage effect
@export var damage_effect_time:float = 1.0
## Colour to set sprite mod to for damage effect
@export var damage_effect_colour:Color = Color(1.0, 0.75, 0.3, 1.0)
var damage_effect_tween:Tween = null
## Used to revert Entity back to original colour after damage effect
var damage_effect_old_mod:Color = Color.WHITE

var tile_marker_pos:Vector2:get=_get_tile_marker_pos,set=_set_tile_marker_pos
func _get_tile_marker_pos() -> Vector2:
	return position + %tile_marker.position
func _set_tile_marker_pos(val:Vector2):
	position = val - %tile_marker.position
## Used because _get_tile_pos is throwing a fix
@onready var tile_marker_node:Marker2D = %tile_marker

## Position of entity in tile space
var tile_pos:Vector2i:get=_get_tile_pos,set=_set_tile_pos
func _get_tile_pos() -> Vector2i:
	if not room:
		return Vector2i(-1,-1)
	return room.tile_pos(position + tile_marker_node.position if tile_marker_node else get_node("tile_marker").position)
func _set_tile_pos(val:Vector2i):
	var old_val = tile_pos
	
	position = room.pos_from_tile(val) - %tile_marker.position
	if val != old_val:
		last_tile_pos = old_val
		_on_entity_tile_changed(old_val)

## Cached version of entity in tile space
var current_tile_pos:Vector2i = Vector2i.ZERO

## Information about the PerTileInfo this Entity is currently on
var per_tile_data:PerTileData:get=_get_per_tile_data
func _get_per_tile_data() -> PerTileData:
	if not room:
		return null
	return room.get_per_tile_data(tile_pos)


## Since Entity can only face UP, DOWN, LEFT, RIGHT, get the closest dir to that
func get_closest_facing_dir(dir:Vector2):
	if absf(dir.x) > absf(dir.y):
		if dir.x < 0:
			return Vector2.LEFT
		elif dir.x > 0:
			return Vector2.RIGHT
	else:
		if dir.y < 0:
			return Vector2.UP
		elif dir.y > 0:
			return Vector2.DOWN
	
	Err.err("Attempted to use get_closest_facing_dir on invalid dir: %s" % dir )
	return Vector2.LEFT

## Vector of direction this Entity is facing
## Can only be set to UP, DOWN, LEFT, RIGHT, otherwise will be rounded
var facing_dir:Vector2 = Vector2.RIGHT:set=_set_facing_dir
func _set_facing_dir(val:Vector2):
	match val:
		Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT:
			facing_dir = val
		_:
			facing_dir = get_closest_facing_dir(val)
	
	try_update_animation()
			
	queue_redraw()
	
## Vector2i version of facing_dir
var facing_dir_i:Vector2i:get=_get_facing_dir_i,set=_set_facing_dir_i
func _get_facing_dir_i() -> Vector2i:
	return Vector2i(facing_dir)
func _set_facing_dir_i(val:Vector2i):
	facing_dir = Vector2(val)
	
var facing_tile_pos:Vector2i:get=_get_facing_tile_pos,set=_set_facing_tile_pos
func _get_facing_tile_pos() -> Vector2i:
	return tile_pos + facing_dir_i
func _set_facing_tile_pos(val:Vector2i):
	facing_dir_i = val - tile_pos
		
var facing_entity:Entity:get=_get_facing_entity
func _get_facing_entity() -> Entity:
	if not room:
		return null
	# self added in ignore due to covering_tiles
	return room.get_entity_at(facing_tile_pos, [self])	

## If not set, Entity will not be saved for saved/loading
@export var do_save:bool = true

## Unique entity id
var entity_id:int
static var next_entity_id:int = 1
var has_been_renamed:bool = false

## Whether this Entity is currently being loaded
var loading:bool = false

## Room this Entity is currently in,
## set in Room
var _room:Room = null
var room:Room:get=_get_room,set=_set_room
func _get_room() -> Room:
	return _room
## If not set, _on_entity_tile_changed not called when room first set
## Use if position needs to be setup before any calls occur
@export var emit_tile_changed_on_room_set:bool=true
func _set_room(val:Room):
	if _room:
		if per_tile_data and self in per_tile_data.entities:
			per_tile_data.remove_entity(self)
		_room.moved_to.disconnect(_on_room_moved_to)
	_room = val
	if _room:
		#Err.err("%s add to room (%s)" % [self, tile_pos])
		var ptd:PerTileData = per_tile_data
		if ptd:
			ptd.add_entity(self)
		last_tile_pos = tile_pos
		if emit_tile_changed_on_room_set:
			_on_entity_tile_changed(tile_pos)
		_room.moved_to.connect(_on_room_moved_to)

## If set, name of sound to play when first encountering this Entity
@export var encounter_sound_name:String = ""

## If set, name of sound to play when Entity dies
@export var die_sound_name:String = ""

## Number of times this Entity has been encountered
var encounter_count:int = 0:set=_set_encounter_count
func _set_encounter_count(val:int):
	encounter_count = val
	if encounter_count > 0:
		just_encountered = true
		encountered.emit()
		if encounter_count == 1:
			if encounter_sound_name:
				Sound.play(encounter_sound_name)
			first_encountered.emit()
		
## Set if this is the first time getting stages after encounter_count has been incremented
var just_encountered:bool


## Emitted when encounter_count = 1
signal first_encountered()
signal encountered()

func _init() -> void:
	entity_id = next_entity_id
	next_entity_id += 1
	
	if not has_been_renamed:
		name = "%s[%d]" % [get_class(), entity_id]

func _notification(what: int) -> void:
	if what == NOTIFICATION_PATH_RENAMED:
		has_been_renamed = true
	
func _on_room_moved_to(_dir:Vector2i):
	encounter_count += 1
	

	
## Recover some health
func heal(amount:float, effect_name:String):
	health = minf(health+amount, max_health)
	healed.emit(amount, effect_name)

signal healed(amount:float, effect_name:String)


#region Save
	
func _ready():
	max_health = max_health

	sprite_node = $sprite
	static_sprite_node = $static_sprite
	
	
	# TODO improve along with drop_shadow
	if remove_unused_sprite and not sprite_node.sprite_frames:
		sprite_node.queue_free()
		sprite_node = null
	else:
		base_sprite_offset = sprite_node.position
		
	if remove_unused_sprite and not static_sprite_node.texture:
		static_sprite_node.queue_free()
		static_sprite_node = null
	else:
		base_static_sprite_offset = static_sprite_node.position
		if static_sprite_node.texture and "test_ent" in static_sprite_node.texture.resource_path:
			Err.warn("Entity %s had test_ent gfx for static sprite" % self, 0)
	
	show_drop_shadow = show_drop_shadow
	
	try_update_animation()

func _draw() -> void:
	pass
	#for point:Vector2 in last_path:
	#	var point_offset = point - position
	#	draw_circle(point_offset, 8.0, Color.RED)
	
	#draw_circle(Vector2.ZERO, 24.0, Color.RED)
	#draw_line(Vector2.ZERO, Vector2(facing_dir)*32.0, Color.RED, 4.0)

## Update which room we are part of, unused rn as handled in Room.add_entity
## since the DOTD and TF merge
func update_room(force_null:bool=false):
	# Check if we are part of a room
	pass
	#if force_null:
	#	room = null
	#else:
	#	var parent_node:Node = get_parent()
	#	while parent_node and not (parent_node is Room):
	#		parent_node = parent_node.get_parent()
	#	if parent_node is Room:
	#		room = parent_node
	#	else:
	#		room = null #redundant ig

func _enter_tree() -> void:
	update_room()
	
	
func _exit_tree() -> void:
	if room and tile_pos != Vector2i(-1,-1):
		var ptd:PerTileData = per_tile_data
		if ptd:
			ptd.remove_entity(self)
		
	update_room(true)
	

## Get the direction between this Entity and another Entity, or Vector2.ZERO
## If they aren't next to each other
func next_to(entity:Entity) -> Vector2i:
	for dir:Vector2i in [
		Vector2i(0,-1),
		Vector2i(0,1),
		Vector2i(-1,0),
		Vector2i(1,0),
	]:
		if entity.tile_pos == tile_pos+dir:
			return dir
	return Vector2.ZERO

## Whether this entity can move to certain tile
## If ignore set, blocking Entities in the ignore list won't be factored in
func can_move_to(move_to_pos:Vector2i, ignore:Array[Entity]=[]) -> bool:
	#var tile_props:TileProps
	#for layer:TileProps.TileType in [TileProps.TileType.WALL, TileProps.TileType.AIR, TileProps.TileType.FLOOR]:
	#	tile_props = room.get_tile_props(move_to_pos, layer)

	var ptd:PerTileData = g.room.get_per_tile_data(move_to_pos)
	if not ptd:
		return false
	if not ptd.can_entity_pass(self):
		return false

	#var move_to_entity:Entity = g.room.get_entity_at(move_to_pos, ignore)
	#if move_to_entity and move_to_entity.solid:
	#	return false
		
	return true
		
## Whether this entity can move in a certain direction
## If ignore set, blocking Entities in the ignore list won't be factored in
func can_move_dir(dir:Vector2i, ignore:Array[Entity]=[]) -> bool:
	#var tp:Vector2i = g.room.tile_pos(position)
	var move_to_pos:Vector2i = tile_pos + dir
	return can_move_to(move_to_pos, ignore) 

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	# Check if we have moved tile
	###Prof.prof_start("Entity_physics_process")
	# TODO optimise
	if room:
		if last_tile_pos != tile_pos:
			var cur_tp = tile_pos
			_on_entity_tile_changed(last_tile_pos)
	#if last_tile_pos != Vector2i(position * g.I_TS):# current_tile_pos:
	#	if room:
	#		_on_entity_tile_changed(last_tile_pos)
	#	last_tile_pos = Vector2i(position * g.I_TS)
	###Prof.prof_end("Entity_physics_process")
		
## Called whenever player's tile changes
## Overwrite as required
func update_player_action():
	# TODO remove for optimisation?
	can_interact = check_can_interact()

func _on_interact_trigger_triggerers_changed(_added:Array[Entity], _removed:Array[Entity]):
	can_interact = check_can_interact()
	
## Whether to enable interaction trigger for this Entity
func check_can_interact() -> bool:
	# Since interact trigger might not have been created yet as room invalid at creation time
	if not interactable or not interact_trigger:
		return false
	
	if not g.player in interact_trigger.triggerers:
		return false
		
	var diff:Vector2i = tile_pos - g.player.tile_pos
	var diff_sign:Vector2i = sign(diff)

	if absi(diff.x) + absi(diff.y) != 1 or diff_sign != g.player.facing_dir_i:
		return false
		
	return true

## How many times this Entity has been interacted with
var interaction_count:int = 0
## Called when interact_trigger actually updated
## Update as required
func interact():
	interaction_count += 1
	if interact_text or interact_dlg_resource:
		Dlg.queue_text(interact_text if interact_text else interact_dlg_resource)
	
## Damage this Entity and set it's damage source
## Returns the actual amount of damage done after damage model/defence applied
func do_damage(amount:float, source:Object=null) -> float:
	if combatant:
		amount = combatant.do_damage(amount, source)
	else:
		if damage_model:
			amount = damage_model.modify_damage(amount, source)
		amount -= base_defence
		amount = maxf(amount, 0.0)
	
	if source:
		last_damage_source = source
		
	if not is_zero_approx(amount):
		health -= amount
		if damage_sound_name:
			Sound.play(damage_sound_name)
		
	do_damage_effect(amount, source)
	return amount
	
## Do the visual effect (not including health bar effect) related to damaging this Entity
func do_damage_effect(amount:float, source:Object=null):
	if not static_sprite_node and not sprite_node:
		return
	if is_zero_approx(damage_effect_time):
		return
		
	var effect_time:float = damage_effect_time * g.action_speed_multiplier
	var effect_peak_frac:float = 0.1
	var old_mod:Color = static_sprite_node.modulate if static_sprite_node else sprite_node.modulate
		
	# Reset if existing
	if damage_effect_tween and damage_effect_tween.is_running():
		damage_effect_tween.kill()
		_on_damage_effect_tween_finished()
		
	damage_effect_tween = create_tween()
	damage_effect_tween.finished.connect(_on_damage_effect_tween_finished, CONNECT_ONE_SHOT)
	
	if static_sprite_node: damage_effect_tween.tween_property(static_sprite_node, "modulate", damage_effect_colour, effect_time*effect_peak_frac)
	if static_sprite_node: damage_effect_tween.set_parallel(true)
	if sprite_node: damage_effect_tween.tween_property(sprite_node, "modulate", damage_effect_colour, effect_time*effect_peak_frac)
	damage_effect_tween.set_parallel(false)
	
	if static_sprite_node: damage_effect_tween.tween_property(static_sprite_node, "modulate", damage_effect_old_mod, effect_time*(1.0-effect_peak_frac))
	if static_sprite_node: damage_effect_tween.set_parallel(true)
	if sprite_node: damage_effect_tween.tween_property(sprite_node, "modulate", damage_effect_old_mod, effect_time*(1.0-effect_peak_frac))
	damage_effect_tween.set_parallel(false)
	
func _on_damage_effect_tween_finished():
	if static_sprite_node: static_sprite_node.modulate = damage_effect_old_mod
	if sprite_node: sprite_node.modulate = damage_effect_old_mod
	
	
## Prefer calling start_die_event() over this when killing Entity
## Called automatically when health reaches 0
## Override as required if you want to e.g. delay death
## But make sure to emit start_died event and set is_dead, deat_cause if not calling super()
func start_die(cause:Object=null):
	# Prevent an invalid instance from being passed
	if cause and not is_instance_valid(cause):
		Err.warn("%s.start_die called with invalid cause" % self)
		cause = null
		
	is_dead = true
	death_cause = cause
	start_died.emit(self, cause)
	if die_immediately:
		die(cause)

## Prefer calling start_die_event() over this when killing Entity
## Override as required
## But make sure to emit died event if not calling super()
func die(cause:Object=null):
	died.emit(self, cause)
	died.emit(self, cause)
	if die_sound_name:
		Sound.play(die_sound_name)
	destroy()
	

## Basically free this Entity
## Called by die, responsible for resetting/deleting the object
func destroy():
	if destroy_sound_name:
		Sound.play(destroy_sound_name)
		
	if interact_trigger:
		interact_trigger.destroy()
	queue_free()



## Fire a ray at a given tile-pos, used for vis checking
func fire_ray_at_tile(tp:Vector2i, max_tiles:int) -> Dictionary:
	###Prof.prof_start("fire_ray_at_tile")
	#var diff:Vector2 = Vector2(tp) - Vector2(tile_pos)
	#var dist_tiles:float = (diff / g.TS).length()
	var dist = (tp-current_tile_pos).length()
	if dist > max_tiles*g.TW:
		return {}
		
	var space_state:PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	
	var col_mask:int =  collision_mask & g.phys_layers_bits["tiles_wall"]# g.phys_layers_tiles_solid  # Tiles only
	
	# Use global coordinates, not local to node
	var query:PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(global_position, tp*g.TS_I, col_mask)
	var result:Dictionary = space_state.intersect_ray(query)
	
	###Prof.prof_end("fire_ray_at_tile")
	return result

#var last_path:Array[Vector2] = []
const CAN_SEE_ENTITY_QUICK_STEP_SIZE:float = 0.4

## Faster and cruder version of can_see_entity
func can_see_entity_quick(entity:Entity, max_tiles:int) -> bool:
	###Prof.prof_start("can_see_entity_quick")
	
	# Do basic range check
	var diff:Vector2 = Vector2(entity.current_tile_pos - current_tile_pos)
	if diff.length() > max_tiles:
		###Prof.prof_end("can_see_entity_quick")
		return false
		
	var tp:Vector2 = Vector2(current_tile_pos)
	tp.x += 0.5
	tp.y += 0.5
	var tp_i:Vector2i = Vector2i.ZERO
	
	var dist:float = 0.0
	var step:Vector2 = diff.normalized()*CAN_SEE_ENTITY_QUICK_STEP_SIZE
	var ptd:PerTileData
	
	#last_path.clear()
	

	while dist < max_tiles:
		tp += step
		dist += CAN_SEE_ENTITY_QUICK_STEP_SIZE
		tp_i.x = int(tp.x)
		tp_i.y = int(tp.y)
		
		#last_path.append(tp*g.TS)
		
		ptd = room.per_tile_data_dict.get(tp_i)
		
		#print(tp,ptd if ptd else "-",ptd.c_solid_layer if ptd else "-","(",dist,"/",max_tiles,")")
		if not ptd or (ptd.c_solid_layer and ptd.c_solid_layer.layer == TileProps.TileType.WALL) :
			###Prof.prof_end("can_see_entity_quick")
			return false
			
		if entity.current_tile_pos == tp_i:
			###Prof.prof_end("can_see_entity_quick")
			return true
			
	###Prof.prof_end("can_see_entity_quick")
	return false
		
		

## Whether this Entity can see a particular Entity
func can_see_entity(entity:Entity, max_tiles:int) -> bool:
	var tp:Vector2i = entity.current_tile_pos
	
	var result:Dictionary = fire_ray_at_tile(tp, max_tiles)
	if not result:
		return true
		
	if result["collider"] == entity:
		return true
		
	return false

## Whether this Entity can see a particular tile
func can_see_tile(tp:Vector2i, max_tiles:int, inclusive:bool=true) -> bool:
	var result:Dictionary = fire_ray_at_tile(tp, max_tiles)
	if not result:
		return true
		
	
	if result["collider"] == room.tiles:
		if inclusive:
			var offsets:Array[Vector2] = [
				Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN,
				Vector2(-1.0, -1.0), Vector2(1.0, -1.0),
				Vector2(-1.0, 1.0), Vector2(1.0, 1.0)]
			for offset:Vector2 in offsets:
				offset *= 10.0
				var col_tp:Vector2i = room.tile_pos(result["position"]+offset)
				if col_tp == tp:
					return true
		else:
			var col_tp:Vector2i = room.tile_pos(result["position"])
			if col_tp == tp:
				return true
	else:
		if inclusive:
			var col_ent := result["collider"] as Entity
			if col_ent and col_ent.tile_pos == tp:
				return true

	return false
	
## Update the animation being used by this Entity, if any.
## Call as required
func update_animation():
	pass

## Update the animation if the node exists	
func try_update_animation() -> bool:
	if not sprite_node:
		return false
	if not sprite_node.sprite_frames:
		return false
		
	update_animation()
	return true
	

## NOT called by a signal
func _on_entity_tile_changed(old_tile: Vector2i) -> void:
	var tp:Vector2i = tile_pos
	old_tile_pos = old_tile

	var old_per_tile_data:PerTileData = room.get_per_tile_data(old_tile)
	if old_per_tile_data:
		old_per_tile_data.remove_entity(self)
		#old_per_tile_data.entities.erase(self)
		
	tile_changed.emit(old_tile)
	
	var new_per_tile_data:PerTileData = room.get_per_tile_data(tp)
	if new_per_tile_data:
		new_per_tile_data.add_entity(self)
		
	current_tile_pos = tp
	
	if interact_trigger and room.is_node_ready():
		# Do ready check in case this is the initial adding of Entities
		if interact_trigger.room != room:
			room.add_entity(interact_trigger)
			
		interact_trigger.tile_pos = current_tile_pos

	# This is in case tile_pos is manually set in between _physics_process
	last_tile_pos = current_tile_pos
	try_update_animation()
	
	if move_sound_names:
		if room and g.level and g.level.room == room:
			var chosen_sound_name:String = move_sound_names.pick_random()
			Sound.play(chosen_sound_name)
	
## Get a list of properties that will be saved/loaded.
## Override as required
func get_save_props() -> Array[String]:
	return [
		"name",
		"health",
		"can_interact",
		"interaction_count"
	]

	
## Get any custom data that needs to be handled in a special way for saving/loading.
## Override load_data to load this
func get_save_custom_data() -> Dictionary:
	return {}
	

	
## Save this Entity to a Resource
func save_data() -> EntityData:
	if not do_save:
		return null
		
	var dat:EntityData = EntityData.new()
	for prop:String in get_save_props():
		var val = get(prop)
		dat.data[prop] = val
		
	dat.custom_data = get_save_custom_data()
		
	dat.scene_path = scene_file_path
	
	dat.add_to_room = true
	
	# Must be set after room property set
	dat.tile_pos = tile_pos
	return dat
	
## Load this Entity's data from a Resource
func load_data(dat:EntityData):
	loading = true
	# We will recreate this if needed later
	if interact_trigger:
		interact_trigger.queue_free()
		interact_trigger = null

	for prop:String in dat.data:
		var val = dat.data[prop]
		set(prop, val)
		
		
## Load elements of this Entity's data that require it to already be ready
func load_data_ready(dat:EntityData):
	tile_pos = dat.tile_pos # Already set in room.load_data?
	# Remake interact_trigger
	interactable = interactable
	loading = false

	

	
#endregion
	
## Create new Entity from save data
## Make sure to call load_data_ready after
static func from_data(dat:EntityData) -> Entity:
	var ent:Entity = load(dat.scene_path).instantiate()
	ent.load_data(dat)
	return ent
		
func _to_string() -> String:
	if not is_instance_valid(self):
		return "-INV-"
		
	var sn:String = scene_file_path.get_file().trim_suffix(".tscn")
	var s:String = "%s(%s)_%d" % [entity_name, sn, entity_id]
	
	return s


func _on_added_to_room(old_room: Room) -> void:
	interactable = interactable
	
	# Done to avoid PTD warnings
	if old_room:
		var old_per_tile_data:PerTileData = old_room.get_per_tile_data(last_tile_pos)
		if old_per_tile_data and self in old_per_tile_data.entities:
			old_per_tile_data.remove_entity(self)
	
	if room:
		var new_per_tile_data:PerTileData = room.get_per_tile_data(last_tile_pos)
		if new_per_tile_data and not self in new_per_tile_data.entities:
			new_per_tile_data.add_entity(self)
		
		last_tile_pos = tile_pos
	else:
		last_tile_pos = current_tile_pos
		
	if g.room and g.room == room:
		encounter_count += 1

#region Stage

## If set, Entity will be destroyed through a die_stage when next possible
var die_queued:bool = false

## Basically a layer over get_stages that only calls get_stages under certain conditions
func get_stages_with_check() -> Array[Stage]:
	if room and room != g.party.current_room:
		return []
	
	if die_queued:
		var die_stage:DieStage = Stage.ms("die", {"target":self})
		return [die_stage]
		
	if has_health and is_zero_approx(health):
		return []
		
	var stages:Array[Stage] = get_stages()
	if just_encountered:
		just_encountered = false
	return stages
	
## Get all the Stages this Entity wants to perform given the context
func get_stages() -> Array[Stage]:
	if room and room == g.party.current_room:
		if not first_encountered:
			set_deferred("first_encountered", true)
	
	var stages:Array[Stage] = []
	
	return stages
	
## Called via Room 
## Override as required
func update_stages():
	pass
	
#endregion
