extends DeckView

class_name ListDeckView

## Propagate up from list_view
signal card_selected(card:Card)
signal highlighted_card_set(card:Card)

@onready var list_view:CardListView = %list_view

func update_info():
	super()
	if deck:
		%list_view.card_list = deck.get_first_named_cards()
	else:
		%list_view.card_list = [] as Array[Card]


func _on_list_view_card_selected(card: Card) -> void:
	card_selected.emit(card)

func _on_list_view_highlighted_card_set(card: Card) -> void:
	highlighted_card_set.emit(card)
