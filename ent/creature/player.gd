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

func _physics_process(delta: float) -> void:
	# Shouldn't run during battles anyway but w/e
	if not g.battle_manager:
		g.time_since_last_battle += delta
	
	if not ending_movement:
		if Input.is_action_pressed("up"):
			facing_dir = Vector2.UP
			if (not doing_movement or facing_dir_i == Vector2i.UP):
				try_do_movement()
		elif Input.is_action_pressed("down"):
			facing_dir = Vector2.DOWN
			if (not doing_movement or facing_dir_i == Vector2i.DOWN):
				try_do_movement()
		elif Input.is_action_pressed("left"):
			facing_dir = Vector2.LEFT
			if (not doing_movement or facing_dir_i == Vector2i.LEFT):
				try_do_movement()
		elif Input.is_action_pressed("right"):
			facing_dir = Vector2.RIGHT
			if (not doing_movement or facing_dir_i == Vector2i.RIGHT):
				try_do_movement()
		else:
			doing_movement = false
		
	super(delta)

func _on_entity_tile_changed(old_tile:Vector2i):
	super(old_tile)
	do_player_action_updates()

func do_player_action_updates():
	for room_ent:Entity in room.entities:
		if room_ent.room != room:
			continue #dude idfk
		room_ent.update_player_action()
		
func _input(ev: InputEvent) -> void:
	if not room or g.text_box.dialogue_line:
		return
	
	if ev.is_action_pressed("start"):
		var pause_screen:PauseScreen = Screen.create_from_name("pause_screen")
		pause_screen.start()
	elif ev.is_action_pressed("debug"):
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
