extends Creature

class_name Player

## Deck consisting of Cards player currently has equipped
@onready var deck:Deck = %deck

## Deck consisting of ALL player cards
@onready var total_deck:Deck = %total_deck

@onready var combatant:PlayerCombatant = %combatant

@onready var inventory:Inventory = %inventory

## Total money player has
@export var starting_money = 0.0
var money:float = 0.0
func change_money(amount:float):
	money += amount
	money_changed.emit(amount)
signal money_changed(amount:float)

func _set_facing_dir(val:Vector2):
	var old_val:Vector2 = facing_dir
	super(val)
	if old_val != val:
		do_player_action_updates()
		
func _set_ending_movement(val:bool):
	var old_val:bool = ending_movement
	super(val)


## When tile changed, use to switch direction without needing to wait
var queued_facing_dirs:Array[Vector2] = []



func _physics_process(delta: float) -> void:
	# Shouldn't run during battles anyway but w/e
	if not g.battle_manager:
		g.time_since_last_battle += delta
	
		
	super(delta)

func _on_entity_tile_changed(old_tile:Vector2i):
	super(old_tile)
	do_player_action_updates()
	
func _on_tile_midpoint_reached():
	super()
	if queued_facing_dirs.is_empty():
		if ending_movement:
			ending_movement = false
	else:
		var next_facing_dir:Vector2 = queued_facing_dirs[-1]
		if next_facing_dir != facing_dir:
			snap_to_nearest_tile()
			facing_dir = next_facing_dir
			try_do_movement()

func do_player_action_updates():
	for room_ent:Entity in room.entities:
		if room_ent.room != room:
			continue #dude idfk
		room_ent.update_player_action()
		
func _input(ev: InputEvent) -> void:
	if not room or g.text_box.dialogue_line:
		return
	
	var input_dir_map:Dictionary[String,Vector2] = {
		"up":Vector2.UP, "down":Vector2.DOWN, "left":Vector2.LEFT, "right":Vector2.RIGHT
	}

	## Update the facing dir/movement of player
	for input:String in input_dir_map:
		if ev.is_action_pressed(input):
			var dir:Vector2 = input_dir_map[input]
			if dir in queued_facing_dirs:
				queued_facing_dirs.erase(dir)
			queued_facing_dirs.append(dir)
			
		elif ev.is_action_released(input):
			var dir:Vector2 = input_dir_map[input]
			if dir in queued_facing_dirs:
				queued_facing_dirs.erase(dir)

	if queued_facing_dirs.is_empty():
		doing_movement = false
	else:
		if not doing_movement and not ending_movement:
			facing_dir = queued_facing_dirs[-1]
			try_do_movement()
	
	
	if ev.is_action_pressed("start"):
		var pause_screen:PauseScreen = Screen.create_from_name("pause_screen")
		pause_screen.start()
	else:
		
		if ev.is_action_pressed("debug"):
			if not g.battle_manager:
				die()
			else:
				g.battle_manager.end()
		
		if ev.is_action_pressed("debug_save"):
			Save.save_to_file("test_save1")
		elif ev.is_action_pressed("debug_load"):
			Save.load_from_file("test_save1")
		
func _ready() -> void:
	super()
	g.reset.connect(_on_reset)
	_on_reset()
		
func die(cause:Object=null):
	Dlg.queue_text(load("res://dlg/dlg_lose.dialogue"))

func finish_die():
	g.player_died.emit()
	var gameover_screen:GameoverScreen = Screen.create_from_name("gameover_screen")
	gameover_screen.start()
	
func _on_reset():
	# Reset level
	combatant.player_levels_dict[1].set_as_current()
	inventory.clear()
	money = starting_money
	
#func get_save_custom_data() -> Dictionary:
#	var dat:Dictionary = super()
#	return dat
	
#func save_data() -> EntityData:
#	var dat:EntityData = super()
#	return dat
	
#func load_data(dat:EntityData):
#	super(dat)

func get_save_props() -> Array[String]:
	var props:Array[String] = super()
	props.append_array(["money"])
	return props

func get_save_custom_data() -> Dictionary:
	var dat:Dictionary = super()
	dat["player_level"] = combatant.level.level
	dat["deck"] = deck.save_data()
	dat["total_deck"] = total_deck.save_data()
	dat["room_name"] = room.room_name
	return dat
	
func save_data() -> EntityData:
	var dat:EntityData = super()
	dat.add_to_room = false
	return dat
	
func load_data(dat:EntityData):
	super(dat)
	
func load_data_ready(dat:EntityData):
	super(dat)
	var cdat:Dictionary = dat.custom_data
	
	var lvl:PlayerLevel = combatant.player_levels_dict[ cdat["player_level"] ]
	lvl.set_as_current()
	deck.load_data(cdat["deck"])
	total_deck.load_data(cdat["total_deck"])
	
func _on_added_to_room(old_room:Room):
	super(old_room)
	process_mode = Node.PROCESS_MODE_INHERIT


func _on_tree_exiting() -> void:
	pass # Replace with function body.
