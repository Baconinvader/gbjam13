extends Screen

class_name BattleScreen

@onready var drawn_card_list_node:DPadCardListView = %drawn_card_list

@onready var text_box:TextBox = %text_box
## Whether or not all the text box lines have been shown
var more_text_to_show:bool:get=_get_more_text_to_show
func _get_more_text_to_show() -> bool:
	if not text_box: return false
	if not text_box.dialogue_line: return false
	if not text_box.dialogue_line.next_id: return false
	
	var last_line:Dictionary = text_box.resource.lines[text_box.dialogue_line.next_id]
	if last_line["type"] == "goto" and last_line["next_id"] == "end":
		return false
	
	return true

## Whether or not we are currentl in the luck minigame
## Set by start_luck_game/end_luck_game
var in_luck_game:bool = false

## Last set of drawn cards
var drawn_cards:Array[Card] = []

## Card the player is using this turn
var turn_card:Card = null:set=_set_turn_card
## Last valid turn card
var last_turn_card:Card
func _set_turn_card(val:Card):
	if turn_card:
		turn_card.use_cancelled.disconnect(_on_turn_card_use_cancelled)
		turn_card.use_ended.disconnect(_on_turn_card_use_ended)
		
	turn_card = val
	
	if turn_card:
		last_turn_card = turn_card
		turn_card.use_cancelled.connect(_on_turn_card_use_cancelled, CONNECT_ONE_SHOT)
		turn_card.use_ended.connect(_on_turn_card_use_ended, CONNECT_ONE_SHOT)
		
	
	turn_card_set.emit(turn_card)
	if %drawn_card_list.highlighted_card != turn_card:
		%drawn_card_list.highlighted_card = turn_card
		
	if turn_card:
		#drawn_card_list_node.get_global_rect().get_center()
		#make_effect("card_use_effect", get_effect_marker_pos("use_card")  )
		pass

signal turn_card_set(card:Card)
	
## Emitted when card selected from drawn_card_list
signal card_selected(card:Card)

## Emitted when card highlighted from drawn_card_list
signal card_highlighted(card:Card)

func _ready():
	super()
	g.player.deck.reset_available()
	%deck.deck = g.player.deck
	%luck_game_base.visible = false
	
	%luck_game_card_list.global_position = %drawn_card_list.global_position
	
	
	Dlg.queue_tut_text("b_start", load("res://dlg/dlg_tut_b_start.dialogue"))
	
var current_combatant:Combatant:get=_get_current_combatant
func _get_current_combatant() -> Combatant:
	return %battle_manager.current
	
var current_combatant_index:Combatant:get=_get_current_combatant_index
func _get_current_combatant_index() -> Combatant:
	return %battle_manager.current_index
	
	
## Set the BattleManager combatants, make sure to call
func setup_combatants(enemies:Array[Combatant]):
	%battle_manager.add_combatant(g.player.combatant)
	for enemy:Combatant in enemies:
		%battle_manager.add_combatant(enemy)
	
## Get one of the numbered combatant views
func get_combatant_view(index:int, big:bool) -> CombatantView:
	var view:CombatantView = %combatant_views.get_node("%s%s" % ["big_" if big else "", index] )
	return view
	
func start(deferred:bool=false):
	super(deferred)
	%battle_manager.start()
	update_enemy_combatant_view()

## Draw new cards if possible, otherwise start refresh cards phase
func try_draw_new_cards() -> bool:
	if g.player.deck.available_cards.size() < 4:
		discard_drawn_cards(true)
		current_combatant.add_named_turn_phase("refresh_cards_phase")
		return false
	else:
		draw_new_cards()
		return true

func draw_new_cards():
	discard_drawn_cards(false)
	
	for i in 4:
		draw_card(false)
		
	make_effect("cards_up_effect", get_effect_marker_pos("from_deck"))
		
	var can_use_count:int = 0
	for card in drawn_cards:
		if card.can_use():
			can_use_count += 1
			
	%drawn_card_list.current_dirs = %drawn_card_list.DIRS.duplicate()
	%drawn_card_list.card_list = drawn_cards
	new_cards_drawn.emit()
signal new_cards_drawn()

## Discard all current drawn_cards
func discard_drawn_cards(update_drawn_card_list:bool=true):
	if drawn_cards:
		make_effect("cards_to_edge_effect", get_effect_marker_pos("cards"))
		
	for existing_card:Card in drawn_cards.duplicate():
		discard_card(existing_card, false)
	
	if update_drawn_card_list:
		%drawn_card_list.card_list = drawn_cards
		
	%drawn_card_list.highlighted_index = -1
		
	


## Discard a Card from drawn_cards
func discard_card(card:Card, update_drawn_card_list:bool=true):
	var card_i:int = drawn_cards.find(card)
	if card_i == -1:
		Err.err("Attempted to discard Card %s, but it wasn't in drawn_cards" % card)
		return
		
	drawn_cards.remove_at(card_i)
	card.use_ended.disconnect(_on_drawn_card_use_ended)
	card.use_started.disconnect(_on_drawn_card_use_started)
	card.use_cancelled.disconnect(_on_drawn_card_use_cancelled)
		
	if update_drawn_card_list:
		%drawn_card_list.current_dirs.remove_at(card_i)
		%drawn_card_list.card_list = drawn_cards
	card_discarded.emit(card)
	
signal card_discarded(card:Card)

## Add a card to drawn_cards
func add_drawn_card(drawn_card:Card, update_drawn_card_list:bool=true):
	drawn_cards.append(drawn_card)
	drawn_card.use_ended.connect(_on_drawn_card_use_ended)
	drawn_card.use_started.connect(_on_drawn_card_use_started)
	drawn_card.use_cancelled.connect(_on_drawn_card_use_cancelled)
	
	if update_drawn_card_list:
		# Find first "unoccupied" dir
		for dir in %drawn_card_list.DIRS:
			if not dir in %drawn_card_list.current_dirs:
				%drawn_card_list.current_dirs.append(dir)
				break
		%drawn_card_list.card_list = drawn_cards
		
	drawn_card_added.emit(drawn_card)
signal drawn_card_added(card:Card)

## Draw a card from Player deck and add to drawn_cards
func draw_card(update_drawn_card_list:bool=true):
	Sound.play("draw_card", true)
	if drawn_cards.size() == 4:
		Err.err("Attempted to draw card, but drawn_cards was already at max size 4")
		return
		
	var drawn_card:Card = g.player.deck.draw_card()
	add_drawn_card(drawn_card, update_drawn_card_list)
	

func _on_battle_manager_ended(winning_side: String) -> void:
	Dlg.queue_tut_text("b_win", load("res://dlg/dlg_tut_b_win.dialogue"))
	queue_free()

func _on_battle_manager_current_set() -> void:
	if not g.battle_manager or not g.battle_manager.current or g.battle_manager.current.side == "Player":
		turn_card = null
	if g.battle_manager:
		%combatant_list.highlighted_combatant = g.battle_manager.current
	
func _on_drawn_card_list_card_selected(card: Card) -> void:
	var cur_phase:TurnPhase = g.battle_manager.current_phase
	if not cur_phase.allow_card_select:
		return
		
	if not card.can_use():
		return
		
	if not turn_card:
		turn_card = card
	card_selected.emit(card)
	
func _on_drawn_card_list_card_highlighted(card: Card) -> void:
	card_highlighted.emit(card)
	
func _on_turn_card_use_ended(_card:Card):
	pass
	
func _on_turn_card_use_cancelled(_card:Card):
	pass
	
func _on_drawn_card_use_started(card:Card):
	discard_card(card)
	
func _on_drawn_card_use_ended(_card:Card):
	pass
	
func _on_drawn_card_use_cancelled(card:Card):
	# Re-add
	add_drawn_card(card)
	


func _on_battle_manager_combatant_added(combatant: Combatant) -> void:
	%combatant_list.combatant_list.append(combatant)
	if combatant.is_node_ready():
		update_enemy_combatant_view()
		%combatant_list.combatant_list = %combatant_list.combatant_list
	else:
		# So combatant becomes ready
		update_enemy_combatant_view.call_deferred()
		%combatant_list.set_deferred("combatant_list", %combatant_list.combatant_list)
	

func _on_battle_manager_combatant_removed(combatant: Combatant) -> void:
	update_enemy_combatant_view()
	%combatant_list.combatant_list.erase(combatant)
	%combatant_list.combatant_list = %combatant_list.combatant_list
	
func update_enemy_combatant_view():
	var new_combatant_to_show:Combatant = null
	for combatant:Combatant in %battle_manager.combatants:
		if combatant.side == "Enemy":
			new_combatant_to_show = combatant
			break
			
	if not new_combatant_to_show:
		var view:CombatantView = get_combatant_view(0, false)
		view.combatant = null
		view.visible = false
		var big_view:CombatantView = get_combatant_view(0, true)
		big_view.combatant = null
		big_view.visible = false
	else:
		var combatant_icon_size:Vector2i = new_combatant_to_show.icon.get_size()
		var big_icon:bool = false
		if combatant_icon_size.x > 32 or combatant_icon_size.y > 32:
			big_icon = true
		
		var view:CombatantView = get_combatant_view(0, big_icon)
		view.visible = true
		if view.combatant != new_combatant_to_show:
			view.combatant = new_combatant_to_show
			
		var unused_view:CombatantView = get_combatant_view(0, not big_icon)
		unused_view.visible = false
	
## Set current informational text
func set_text(text:String):
	var text_res:DialogueResource = DialogueManager.create_resource_from_text("~ t\n%s" % text)
	%text_box.start(text_res, "t")
	
## Set current informational text to info about a given card
func set_card_text(card:Card, detail:bool=true):
	var text:String
	if detail:
		text = "%s    Cost\\: %d Luck\\nDesc\\: %s" % [card.suit_card_name, card.use_cost, card.description]
	else:
		text = "%s - LCK-%d" % [card.description, card.use_cost]
		
	set_text(text)
	
			
func _on_drawn_card_list_highlighted_card_set(card: Card) -> void:
	%card_info.card = card
	
	if %drawn_card_list.old_highlighted_index == -1:
		return
	
	if card and (not turn_card or turn_card == card):
		set_card_text(card)


func _on_battle_manager_current_phase_started(phase: TurnPhase) -> void:
	var phase_text:String = phase.get_started_text()
	if phase_text: set_text(phase_text)
	phase.waiting_for_confirmation_started.connect(_on_phase_waiting_for_confirmation_started)
	phase.waiting_for_confirmation_ended.connect(_on_phase_waiting_for_confirmation_ended)
	%drawn_card_list.allow_selection = phase.allow_card_select

func _on_battle_manager_current_phase_ended(phase: TurnPhase) -> void:
	var phase_text:String = phase.get_ended_text()
	if phase_text: set_text(phase_text)
	phase.waiting_for_confirmation_started.disconnect(_on_phase_waiting_for_confirmation_started)
	phase.waiting_for_confirmation_ended.disconnect(_on_phase_waiting_for_confirmation_ended)
	
func _on_phase_waiting_for_confirmation_started(phase:TurnPhase):
	%text_box.progress.visible = true
func _on_phase_waiting_for_confirmation_ended(phase:TurnPhase):
	%text_box.progress.visible = false
	
signal luck_game_started()
signal luck_game_ended(success:bool, chosen_card:Card)
	
func start_luck_game(game_time:float):
	if not turn_card:
		Err.err("Attempted to start luck game, but there was no turn_card")
		return
	
	set_text("Select a card with\\nLuck Cost > %d" % last_turn_card.use_cost)
	%drawn_card_list.visible = false
	%luck_game_base.visible = true
	
	%luck_game_card_list.card_list = %drawn_card_list.card_list
	%luck_game_card_list.current_dirs = %drawn_card_list.current_dirs
	
	%luck_game_timer.wait_time = game_time
	%luck_game_timer.start()
	
	in_luck_game = true
	Sound.play("luck_game_tick")
	luck_game_started.emit()

func _physics_process(_delta: float) -> void:
	if in_luck_game:
		if g.text_box.resource:
			%luck_game_timer.paused = true
		else:
			%luck_game_timer.paused = false
	

func _on_luck_game_timer_timeout() -> void:
	if in_luck_game:
		end_luck_game(null)

func _on_luck_game_card_list_card_selected(card: Card) -> void:
	if not in_luck_game:
		Err.err("luck game card list selected Card out of luck game")
	end_luck_game(card)

func _on_luck_game_card_list_highlighted_card_set(card: Card) -> void:
	# So we don't override immediately
	if not in_luck_game: return
	if not card: return
	
	var valid:bool = card.use_cost >= last_turn_card.use_cost
	var text:String = "%s\\nLCK %d %s LCK %d" % [card.suit_card_name, card.use_cost,
	">" if valid else "<",
	last_turn_card.use_cost]
	if valid:
		text += "\\n%s" % "VALID CARD"
	
	set_text(text)


## Called via selection or timeout
func end_luck_game(chosen_card:Card):
	in_luck_game = false
	%drawn_card_list.visible = true
	%luck_game_base.visible = false
	
	Sound.stop("luck_game_tick")
	
	var success:bool
	if chosen_card and chosen_card.use_cost >= last_turn_card.use_cost:
		success = true
		Sound.play("gamble_win")
	else:
		success = false
		Sound.play("gamble_lose")
		
	luck_game_ended.emit(success, chosen_card)
		
func get_combatant_effect_pos(combatant:Combatant):
	return get_effect_marker_pos(combatant.side.to_lower())
		
func get_effect_marker_pos(marker_name:String) -> Vector2:
	if not g.battle_manager.current:
		return super(marker_name)
	# Set position based on who's turn it is
	if marker_name == "user_side":
		if g.battle_manager.current.side == "Enemy":
			return super("enemy")
		elif g.battle_manager.current.side == "Player":
			return super("player")
	elif marker_name == "opponent_side":
		if g.battle_manager.current.side == "Enemy":
			return super("player")
		elif g.battle_manager.current.side == "Player":
			return super("enemy")
	
	return super(marker_name)
