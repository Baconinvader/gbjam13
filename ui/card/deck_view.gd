extends Control

class_name DeckView

@export var detail_font_colour_index:G.PaletteColour = G.PaletteColour.YELLOW
@export var detail_font_alt_colour_index:G.PaletteColour = G.PaletteColour.ORANGE


## The actual deck to display
@export var deck:Deck:set=_set_deck
func _set_deck(val:Deck):
	if deck:
		deck.cards_changed_tick.disconnect(_on_deck_cards_changed_tick)
		deck.cards_reordered.disconnect(_on_deck_cards_reordered)
		deck.available_cards_changed_tick.disconnect(_on_deck_available_cards_changed_tick)
	deck = val
	if deck:
		deck.cards_changed_tick.connect(_on_deck_cards_changed_tick)
		deck.cards_reordered.connect(_on_deck_cards_reordered)
		deck.available_cards_changed_tick.connect(_on_deck_available_cards_changed_tick)
	if deck and is_node_ready():
		update_info()
	
func _on_deck_cards_reordered():
	update_info()
	
func _on_deck_cards_changed_tick(_added:Array[Card], _removed:Array[Card]):
	update_info()
	
func _on_deck_available_cards_changed_tick(_added:Array[Card], _removed:Array[Card]):
	update_info()
	
func update_info():
	update_details()
	
## Update details label
func update_details():
	%details.text = \
	"""
	%s:
	Cards:%d/%d
	Available:%d
	""" % [deck.deck_name, deck.cards.size(), deck.max_cards, deck.available_cards.size()]

func _ready() -> void:
	deck = deck
	g.apply_palette_to_theme(%details.theme, detail_font_colour_index, detail_font_alt_colour_index)
