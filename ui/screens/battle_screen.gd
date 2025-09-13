extends Screen

class_name BattleScreen

## Last set of drawn cards
var drawn_cards:Array[Card] = []

## Card the player is using this turn
var turn_card:Card = null:set=_set_turn_card
func _set_turn_card(val:Card):
	turn_card = val
	turn_card_set.emit(turn_card)

signal turn_card_set(card:Card)
	
## Emitted when card selected from drawn_card_list
signal card_selected(card:Card)

func _ready():
	super()
	g.player.deck.reset_available()
	%deck.deck = g.player.deck
	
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
func get_combatant_view(index:int) -> CombatantView:
	var view:CombatantView = %combatant_views.get_node("%s" % index)
	return view
	
func start(deferred:bool=false):
	super(deferred)
	%battle_manager.start()
	update_enemy_combatant_view()

func draw_new_cards():
	drawn_cards.clear()
	
	for i in 4:
		var drawn_card:Card = g.player.deck.draw_card()
		drawn_cards.append(drawn_card)
	
	%drawn_card_list.current_dirs = %drawn_card_list.DIRS
	%drawn_card_list.card_list = drawn_cards

func _on_battle_manager_ended(winning_side: String) -> void:
	print(winning_side)
	queue_free()

func _on_battle_manager_current_set() -> void:
	turn_card = null

func _on_drawn_card_list_card_selected(card: Card) -> void:
	if not turn_card:
		turn_card = card
	card_selected.emit(card)


func _on_battle_manager_combatant_added(combatant: Combatant) -> void:
	update_enemy_combatant_view()

func _on_battle_manager_combatant_removed(combatant: Combatant) -> void:
	update_enemy_combatant_view()
	
func update_enemy_combatant_view():
	var new_combatant_to_show:Combatant = null
	for combatant:Combatant in %battle_manager.combatants:
		if combatant.side == "Enemy":
			new_combatant_to_show = combatant
			break
			
	var view:CombatantView = get_combatant_view(0)
	if view.combatant != new_combatant_to_show:
		view.combatant = new_combatant_to_show
	
			
func _on_drawn_card_list_highlighted_card_set(card: Card) -> void:
	%card_info.card = card
