extends Creature

class_name Player

## Deck consisting of Cards player currently has equipped
@onready var deck:Deck = %deck

## Deck consisting of ALL player cards
@onready var total_deck = %total_deck

@onready var combatant:PlayerCombatant = %combatant

func _physics_process(delta: float) -> void:
	if not ending_movement:
		if Input.is_action_pressed("up") and (not doing_movement or facing_dir_i == Vector2i.UP):
			facing_dir = Vector2.UP
			doing_movement = true
		elif Input.is_action_pressed("down") and (not doing_movement or facing_dir_i == Vector2i.DOWN):
			facing_dir = Vector2.DOWN
			doing_movement = true
		elif Input.is_action_pressed("left") and (not doing_movement or facing_dir_i == Vector2i.LEFT):
			facing_dir = Vector2.LEFT
			doing_movement = true
		elif Input.is_action_pressed("right") and (not doing_movement or facing_dir_i == Vector2i.RIGHT):
			facing_dir = Vector2.RIGHT
			doing_movement = true
		else:
			doing_movement = false
		
	super(delta)

func _on_entity_tile_changed(old_tile:Vector2i):
	super(old_tile)
	for room_ent:Entity in room.entities:
		room_ent.update_player_tile(old_tile)
		
func _input(ev: InputEvent) -> void:
	if ev.is_action_pressed("start"):
		var pause_screen:PauseScreen = Screen.create_from_name("pause_screen")
		pause_screen.start()
