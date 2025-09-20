extends Node

class_name Deck

## The order in which to have the suits when organising the deck
const SUIT_NAME_ORDER:Array[String] = ["skull", "heart", "blade", "shield"]

@export var deck_name:String = "Deck"

## If set != -1, maximum number of cards in Deck
@export var max_cards:int = -1

## Initial cards to load the deck with
@export var start_card_names:Array[String] = []



## Full list of all cards
var cards:Array[Card] = []
## Dict of cards by name
var cards_dict:Dictionary[String, Array] = {}

## Undrawn cards
var available_cards:Array[Card] = []


## Emitted whenever cards list changed
signal cards_changed(added:Card, removed:Card)

var tick_added_cards:Array[Card] = []
var tick_removed_cards:Array[Card] = []
## Like cards_changed but only emitted once per tick for optimisation
signal cards_changed_tick(added:Array[Card], removed:Array[Card])



## Emitted whenever available cards list changed
signal available_cards_changed(added:Card, removed:Card)

var tick_added_available_cards:Array[Card] = []
var tick_removed_available_cards:Array[Card] = []
## Like cards_changed but only emitted once per tick for optimisation
signal available_cards_changed_tick(added:Array[Card], removed:Array[Card])

# Emitted whenever the card list is the same but the card ordering has changed
signal cards_reordered()

## Whether or not a Card can be added to this Dec
## Includes size checks
func can_add_card(card:Card) -> bool:
	if max_cards != -1 and cards.size() == max_cards:
		return false
		
	if not card.can_add_to_deck(self):
		return false
		
	return true

## Attempt to add Card to Deck, returns if successful.
## Includes size checks
func try_add_card(card:Card) -> bool:
	var res:bool = can_add_card(card)
	if not res:
		return false

	var add_res:bool = add_card(card)
	if not add_res:
		return false
	return true

## Add card to deck
func add_card(card:Card) -> bool:
	if card in cards:
		Err.err("Attempted to add Card %s to Deck %s, but it was already present" % [card, self])
		return false
		
	if card.get_parent():
		card.get_parent().remove_child(card)
		
	%card_nodes.add_child(card)
	cards.append(card)
	reset_available()
	card.deck = self
	
	var named_card_list:Array = cards_dict.get(card.suit_card_name, [])
	named_card_list.append(card)
	cards_dict[card.suit_card_name] = named_card_list
	
	tick_added_cards.append(card)
	cards_changed.emit(card, null)
	return true
	
## Remove Card from Deck.
## Does NOT free Card
func remove_card(card:Card) -> bool:
	var card_index:int = cards.rfind(card)
	if card_index == -1:
		Err.err("Attempted to remove Card %s from Deck %s, but it wasn't present" % [card, self])
		return false
	
	%card_nodes.remove_child(card)
	cards.pop_at(card_index)
	reset_available()
	card.deck = null
	
	var named_card_list:Array = cards_dict.get(card.suit_card_name, [])
	named_card_list.erase(card)
	if named_card_list.is_empty():
		cards_dict.erase(card.suit_card_name)
	else:
		cards_dict[card.suit_card_name] = named_card_list
	
	tick_removed_cards.append(card)
	cards_changed.emit(null, card)
	
	return true
	
## Attempt to move Card to another Deck.
## Returns if successful
func move_card(card:Card, to_deck:Deck) -> bool:
	if not to_deck.can_add_card(card):
		return false
		
	var rem_res:bool = remove_card(card)
	if not rem_res: return false
	
	var add_res:bool = to_deck.add_card(card)
	if not add_res:
		add_card(card)
		return false
		
	return true
	
## Remove all cards
func clear_cards():
	while cards:
		var existing_card:Card = cards[-1]
		remove_card(existing_card)
		existing_card.free()
		
	var remaining_cards:Array[Node] = %card_nodes.get_children()
	if remaining_cards:
		Err.warn("Attempted to clear all cards from Deck %s, but %d remained" % [self, remaining_cards.size()])

## Replace all existing cards with new cards
func set_cards(new_cards:Array[Card]):
	clear_cards()
	for new_card:Card in new_cards:
		add_card(new_card)

## Get the names of all the Cards in this Deck
func get_card_names() -> Array[String]:
	var card_names:Array[String] = []
	for card:Card in cards:
		card_names.append(card.card_name)
	return card_names
	
## Get the scene names of all the Cards in this Deck
func get_card_scene_names() -> Array[String]:
	var card_names:Array[String] = []
	for card:Card in cards:
		card_names.append(card.scene_name)
	return card_names


## Generate a set of new Cards and then replace existing cards with them
func set_cards_from_names(new_card_names:Array[String]):
	var new_cards:Array[Card] = []
	for new_card_name:String in new_card_names:
		var new_card:Card = Card.create_from_name(new_card_name)
		if not new_card:
			continue
		new_cards.append(new_card)
	set_cards(new_cards)
	
## Draw the top card from the available cards
func draw_card(front:bool=false) -> Card:
	if available_cards.is_empty():
		Err.err("Attempted to draw Card from Deck %s, but available_cards was empty" % self)
		return null
	
	var card:Card
	if front:
		card = available_cards.pop_front()
	else:
		card = available_cards.pop_back()
		
	tick_removed_available_cards.append(card)
	available_cards_changed.emit(null, card)
	return card

func add_available_card(card:Card, front:bool=true):
	if card in available_cards:
		Err.err("Attempted to add Card %s to Deck %s available cards, but it was already present" % [card, self])
		return false
		
	if front:
		available_cards.push_front(card)
	else:
		available_cards.push_back(card)

	tick_added_available_cards.append(card)
	available_cards_changed.emit(card, null)

## Shuffle the available cards
func shuffle_available():
	available_cards.shuffle()
	
	
## Make available cards a copy of card_list
func reset_available():
	var old_available_cards = available_cards.duplicate()
	available_cards = cards.duplicate()
	for old_card:Card in old_available_cards:
		if not old_card in available_cards:
			tick_removed_available_cards.append(old_card)
			available_cards_changed.emit(null, old_card)
	for new_card:Card in available_cards:
		if not new_card in old_available_cards:
			tick_added_available_cards.append(new_card)
			available_cards_changed.emit(new_card, null)
	
## Get the first Card for each card name in this Deck
func get_first_named_cards() -> Array[Card]:
	var named_cards:Array[Card] = []
	
	var last_name:String = "NO CARD"
	# Maintain order
	for card:Card in cards:
		if card.suit_card_name != last_name:
			last_name == card.suit_card_name
			named_cards.append(card)
	
	#for named_card_list:Array in cards_dict.values():
	#	named_cards.append(named_card_list[0])
	return named_cards
	
## Randomly shuffle cards
func organise_shuffle():
	cards.shuffle()
	reset_available()
	cards_reordered.emit()
	
	
## Organise card list low -> high cost
func organise_by_cost():
	cards.sort_custom(_card_sort_cost)
	reset_available()
	cards_reordered.emit()
func _card_sort_cost(a:Card, b:Card) -> bool:
	return a.base_use_cost < b.base_use_cost


## Organise card list by grouping same name cards
func organise_by_name():
	var suit_card_names:Array[String] = cards_dict.keys()
	suit_card_names.sort_custom(_card_sort_suit_name)
	
	var new_cards:Array[Card] = []
	for sorted_name:String in suit_card_names:
		var cards_of_name:Array = cards_dict[sorted_name]
		new_cards.append_array(cards_of_name)
	# Shouldn't usually set cards directly but since values are all the same it should work
	cards = new_cards
	reset_available()
	cards_reordered.emit()
		
func _card_sort_suit_name(a:String, b:String):
	var c1:Card = cards_dict[a][0] as Card
	var c2:Card = cards_dict[b][0] as Card
	if c1.suit == c2.suit:
		return c1.base_use_cost < c2.base_use_cost
	else:
		return SUIT_NAME_ORDER.find(c1.suit) < SUIT_NAME_ORDER.find(c2.suit)
	

	
func _ready():
	if start_card_names:
		set_cards_from_names(start_card_names)
	
func _physics_process(_delta: float) -> void:
	if not (tick_added_cards.is_empty() and tick_removed_cards.is_empty()):
		cards_changed_tick.emit(tick_added_cards.duplicate(), tick_removed_cards.duplicate())
			
		tick_added_cards.clear()
		tick_removed_cards.clear()
		
	if not (tick_added_available_cards.is_empty() and tick_removed_available_cards.is_empty()):
		available_cards_changed_tick.emit(tick_added_available_cards.duplicate(), tick_removed_available_cards.duplicate())
			
		tick_added_available_cards.clear()
		tick_removed_available_cards.clear()
		
## Save this Deck to a Resource
func save_data() -> DeckData:
	var dat:DeckData = DeckData.new()
	
	dat.deck_name = deck_name
	dat.max_cards = max_cards
	dat.card_names = get_card_scene_names()
	
	return dat
	
## Load this Deck's data from a Resource
func load_data(dat:DeckData):
	deck_name = dat.deck_name
	max_cards = dat.max_cards
	set_cards_from_names(dat.card_names)
		
