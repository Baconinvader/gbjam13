extends Combatant

class_name PlayerCombatant

var max_luck:float = 10.0
var luck:float = max_luck

func change_luck(amount:float):
	info_updated.emit()
	luck += amount
	luck = clampf(luck, 0.0, max_luck)

func _input(ev: InputEvent) -> void:
	if not g.battle_screen or g.battle_manager.current != self:
		return
	if g.battle_screen.turn_card:
		return
	
	
			
		
func _on_battle_started():
	super()
	g.player.deck.shuffle_available()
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
		g.text_box.start(load("res://dlg/dlg_win.dialogue"), "start")
	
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
