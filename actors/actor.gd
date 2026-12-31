extends Node

class_name Actor

@export var actor_name:String = "Actor"

## Display name for Actor
var pretty_name:String:get=_get_pretty_name
func _get_pretty_name() -> String:
	return get_pretty_name()
	
## Override as required
func get_pretty_name() -> String:
	return actor_name.capitalize()

## Room this Actor is currently in, if any
## original set in Room
var _room:Room = null
var room:Room:get=_get_room,set=_set_room
func _get_room() -> Room:
	return _room
func _set_room(val:Room):
	if _room:
		_room.moved_to.disconnect(_on_room_moved_to)
	_room = val
	if _room:
		_room.moved_to.connect(_on_room_moved_to)
	 
		
signal added_to_room(old_room:Room)

## If not set, Actor will not be saved for saved/loading
@export var do_save:bool = true

## Unique actor id
var actor_id:int
static var next_actor_id:int = 1
var has_been_renamed:bool = false

## If set, name of sound to play when first encountering this Actor
@export var encounter_sound_name:String = ""

## If set, name of sound to play when Actor dies
@export var die_sound_name:String = ""

## Number of times this Actor has been encountered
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
	actor_id = next_actor_id
	next_actor_id += 1
	
	if not has_been_renamed:
		name = "%s[%d]" % [get_class(), actor_id]

func _notification(what: int) -> void:
	if what == NOTIFICATION_PATH_RENAMED:
		has_been_renamed = true

## Whether this Actor is currently being loaded
var loading:bool = false

@export var max_health:float = -1.0
@onready var health:float = max_health

## Change health of actor
func change_health(amount:float, cause:Object=null):
	health += amount
	if health <= 0:
		die(cause)


## Whether this Actor should be considered to have a health system or not
var has_health:
	get: return true if max_health > 0.0 else false
@export_range(0,5,1.0) var base_defence:float = 0.0
	
	
## If set, Actor will be destroyed through a die_stage when next possible
var die_queued:bool = false

## If not set, destroy() will not be called on Actor death
@export var destroy_on_die:bool = true
## Emitted when die() called
signal died(actor:Actor, cause:Object)
	

## If set, texture to display in ActorView
@export var tex:Texture2D = preload("res://res/gfx/ent/test_ent1.tres"):set=_set_tex
func _set_tex(val:Texture2D):
	var old_val:Texture2D = tex
	tex = val
	if old_val != val:
		tex_changed.emit(old_val)
		
## Emitted whenever Actor detail texture changes
signal tex_changed(old_val:Texture2D)

@export var small_tex:Texture2D:set=_set_small_tex
func _set_small_tex(val:Texture2D):
	var old_val:Texture2D = small_tex
	small_tex = val
	if old_val != val:
		small_tex_changed.emit(old_val)
		
## Emitted whenever Actor small texture changes
signal small_tex_changed(old_val:Texture2D)

## Called by Room
func update_room():
	pass
	
func _on_room_moved_to(_dir:Vector2i):
	encounter_count += 1
	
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
	
## Get all the Stages this Actor wants to perform given the context
func get_stages() -> Array[Stage]:
	if room and room == g.party.current_room:
		if not first_encountered:
			set_deferred("first_encountered", true)
	
	var stages:Array[Stage] = []
	
	return stages
	

## Called via Room whenever orders are set
## Override as required
func update_order():
	pass
	
## Called via Room whenever stages are set
## Override as required
func update_stages():
	pass

	


	
## Destroy this Actor in a "pretty" way
func die(cause:Object=null):
	died.emit(self, cause)
	if die_sound_name:
		Sound.play(die_sound_name)
	if destroy_on_die:
		destroy()
	

## Basically free this Actor
func destroy():
	die_queued = false
	queue_free()
	
#region Save
	
## Get a list of properties that will be saved/loaded.
## Override as required
func get_save_props() -> Array[String]:
	return [
		"name",
	]
	
## Get any custom data that needs to be handled in a special way for saving/loading.
## Override load_data to load this
func get_save_custom_data() -> Dictionary:
	return {}
	

	
## Save this Actor to a Resource
func save_data() -> ActorData:
	if not do_save:
		return null
		
	var dat:ActorData = ActorData.new()
	for prop:String in get_save_props():
		var val = get(prop)
		dat.data[prop] = val
		
	dat.custom_data = get_save_custom_data()
		
	dat.scene_path = scene_file_path
	
	dat.add_to_room = true
	
	return dat
	
## Load this Actor's data from a Resource
func load_data(dat:ActorData):
	loading = true

	for prop:String in dat.data:
		var val = dat.data[prop]
		set(prop, val)
		
		
## Load elements of this Actor's data that require it to already be ready
func load_data_ready(dat:ActorData):
	loading = false

	

	
#endregion
	
## Create new Actor from save data
## Make sure to call load_data_ready after
static func from_data(dat:ActorData) -> Actor:
	var ent:Actor = load(dat.scene_path).instantiate()
	ent.load_data(dat)
	return ent
		
func _to_string() -> String:
	if not is_instance_valid(self):
		return "-INV-"
		
	var sn:String = scene_file_path.get_file().trim_suffix(".tscn")
	var s:String = "%s(%s)_%d" % [actor_name, sn, actor_id]
	
	return s


func _on_added_to_room(_old_room: Room) -> void:
	if g.party.current_room and g.party.current_room == room:
		encounter_count += 1
