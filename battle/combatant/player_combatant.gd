extends Combatant

class_name PlayerCombatant

var max_luck:float = 10.0
var luck:float = max_luck

func change_health(amount:float):
	var old_val:float = health
	super(amount)
	if old_val <= health:
		Sound.play("heal", true)

func change_luck(amount:float):
	var old_val:float = luck
	info_updated.emit()
	luck += amount
	luck = clampf(luck, 0.0, max_luck)
	if old_val <= luck:
		Sound.play("heal", true)

## All potential player levels
@export var player_levels:Array[PlayerLevel] = []:set=_set_player_levels
func _set_player_levels(val:Array[PlayerLevel]):
	player_levels = val
	player_levels_dict.clear()
	for player_level:PlayerLevel in player_levels:
		player_levels_dict[player_level.level] = player_level
	
var player_levels_dict:Dictionary[int, PlayerLevel] = {}
	
## Used for upgrading health/luck over time
var level:PlayerLevel = null
## The next PlayerLevel the Player is aiming for, if any
var next_level:PlayerLevel:get=_get_next_level
func _get_next_level() -> PlayerLevel:
	if not level:
		return player_levels[0]
	return player_levels_dict.get(level.level+1)
		

## Used to track progress between levels
var experience:float = 0.0
	
## Handle level ups using Dlg
func change_experience(amount:float):
	experience += amount
	
func get_default_icon(small:bool=false) -> Texture2D:
	return null

func _ready() -> void:
	super()
	level = player_levels_dict[1]

func _input(ev: InputEvent) -> void:
	if not g.battle_screen or g.battle_manager.current != self:
		return
	if g.battle_screen.turn_card:
		return
	
	
			
		
func _on_battle_started():
	super()
	#luck = max_luck
	g.player.deck.shuffle_available()
	Sound.play("shuffle", true)
	
	g.battle_screen.turn_card_set.connect(_on_battle_screen_turn_card_set)
	g.battle_manager.ended.connect(_on_battle_manager_ended, CONNECT_ONE_SHOT)
	
	g.battle_screen.drawn_card_added.connect(_on_battle_screen_drawn_card_added)
	
func _on_battle_screen_turn_card_set(card:Card):
	if card:
		card.use_cancelled.connect(_on_card_use_cancelled, CONNECT_ONE_SHOT)
		card.use_ended.connect(_on_card_use_ended, CONNECT_ONE_SHOT)
		card.start_use()
		
func _on_battle_screen_drawn_card_added(card:Card):
	pass	
	
func _on_card_use_cancelled(_card:Card):
	g.battle_screen.turn_card = null
	add_named_turn_phase("player_choose_card_phase")
	
func _on_card_use_ended(_card:Card):
	pass
	# Handled by TurnPhases and Combatant now
	#turn_ended.emit(self)

	
func _on_battle_manager_ended(winning_side:String):
	if winning_side == "Player":
		Dlg.queue_text(load("res://dlg/dlg_win.dialogue"))
	elif winning_side == "Escape":
		Dlg.queue_text(load("res://dlg/dlg_escape.dialogue"))
	else:
		
		g.player.die()
	
func do_turn_phases():
	add_named_turn_phase("player_choose_action_phase")
	super()
			
func reset():
	luck = max_luck
	super()

func _on_turn_ended(_combatant: Combatant) -> void:
	pass

func _on_turn_started(combatant: Combatant) -> void:
	g.battle_screen.discard_drawn_cards()
