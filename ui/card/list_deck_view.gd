extends DeckView

class_name ListDeckView

@export var details_flash_time:float = 1.0
var flash_tween:Tween = null

## Propagate up from list_view
signal card_selected(card:Card)
signal highlighted_card_set(card:Card)

@onready var list_view:CardListView = %list_view

@export var card_diff_sep:float:
	get: return %list_view.card_diff_sep if %list_view else 0.0
	set(val): if %list_view: %list_view.card_diff_sep = val
	
@export var card_same_sep:float:
	get: return %list_view.card_same_sep if %list_view else 0.0
	set(val): if %list_view: %list_view.card_same_sep = val

@export var card_highlight_offset:Vector2:
	get: return %list_view.card_highlight_offset if %list_view else Vector2.ZERO
	set(val): if %list_view: %list_view.card_highlight_offset = val

var highlighted_index:
	get: return %list_view.highlighted_index if %list_view else -1
	set(val): if %list_view: %list_view.highlighted_index = val

var highlighted_view:
	get: return %list_view.highlighted_view if %list_view else null
	set(val): if %list_view: %list_view.highlighted_view = val

var highlighted_card:
	get: return %list_view.highlighted_card if %list_view else null
	set(val): if %list_view: %list_view.highlighted_card = val

func update_info():
	super()
	
	%details.size = %list_view.size
	%details.position = %list_view.position
	
	if deck:
		%list_view.card_list = deck.get_first_named_cards()
	else:
		%list_view.card_list = [] as Array[Card]


func _on_list_view_card_selected(card: Card) -> void:
	card_selected.emit(card)

func _on_list_view_highlighted_card_set(card: Card) -> void:
	highlighted_card_set.emit(card)
	

	
## Update details label
func update_details():
	var cards_text:String = "Cards:%d/%d" % [deck.cards.size(), deck.max_cards]\
	if deck.max_cards != -1 else "Cards:%d" % [deck.cards.size()]
	%details.text = \
	"""
	%s:
	%s
	""" % [deck.deck_name, cards_text]


	
## Temporarily show the details
func start_details_flash():
	if flash_tween and flash_tween.is_running():
		flash_tween.kill()
		end_details_flash()
		
	#g.apply_palette_to_theme(%details.theme, G.PaletteColour.DARK_PURPLE, G.PaletteColour.ORANGE)
	%details.add_theme_color_override("font_color", g.get_palette_colour(G.PaletteColour.PURPLE))
	%details.add_theme_color_override("font_outline_color", g.get_palette_colour(G.PaletteColour.ORANGE))
	%details.add_theme_color_override("font_shadow_color", g.get_palette_colour(G.PaletteColour.ORANGE))
	%details.z_index = 999
		
	flash_tween = create_tween()
	flash_tween.tween_interval(details_flash_time)
	flash_tween.tween_callback(end_details_flash)
		
	
func end_details_flash():
	#g.apply_palette_to_theme(%details.theme, detail_font_colour_index, detail_font_alt_colour_index)
	%details.remove_theme_color_override("font_color")
	%details.remove_theme_color_override("font_outline_color")
	%details.remove_theme_color_override("font_shadow_color")
	%details.z_index = 0


func _on_list_view_allow_selection_set(old_val: bool) -> void:
	if %list_view.allow_selection:
		start_details_flash()
