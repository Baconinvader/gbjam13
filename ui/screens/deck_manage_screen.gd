extends Screen

class_name DeckManageScreen

var selected_deck_view:ListDeckView
var selected_deck:Deck:
	get: return selected_deck_view.deck if selected_deck_view else null

## Card currently highlighted by either deck
var highlighted_card:Card:set=_set_highlighted_card
func _set_highlighted_card(val:Card):
	highlighted_card = val
	%highlight_card_info.card = highlighted_card
	if not highlighted_card:
		%amount_compare.visible = false
		return
	%amount_compare.visible = true
	var held:int = g.player.deck.cards_dict.get(highlighted_card.card_name,[]).size()
	var have:int = g.player.total_deck.cards_dict.get(highlighted_card.card_name,[]).size()
	
	var compare_text:String = "Held:x%d\nHave:x%d" % [held,have]
	if selected_deck.cards_dict.get(highlighted_card.card_name):
		compare_text += "\nA - Move"
	%amount_compare.text = compare_text

func _ready() -> void:
	super()
	%deck.deck = g.player.deck
	%total_deck.deck = g.player.total_deck
	
	switch_selected_deck_view()
	
func _input(ev: InputEvent) -> void:
	super(ev)
	if ev.is_action_pressed("up") or ev.is_action_pressed("down"):
		switch_selected_deck_view()
		
func switch_selected_deck_view():
	if selected_deck_view:
		selected_deck_view.list_view.allow_selection = false
		if selected_deck_view == %total_deck:
			selected_deck_view = %deck
		else:
			selected_deck_view = %total_deck
	else:
		%deck.list_view.allow_selection = false
		selected_deck_view = %total_deck
		
	selected_deck_view.list_view.allow_selection = true
			

func _on_deck_card_selected(card: Card) -> void:
	var res = %deck.deck.move_card(card, %total_deck.deck)
	%total_deck.deck.organise_by_name()

func _on_total_deck_card_selected(card: Card) -> void:
	var res = %total_deck.deck.move_card(card, %deck.deck)
	%deck.deck.organise_by_name()


func _on_deck_highlighted_card_set(card: Card) -> void:
	if not selected_deck_view == $deck:
		return
	if card or (highlighted_card and highlighted_card.deck == g.player.deck):
		highlighted_card = card

func _on_total_deck_highlighted_card_set(card: Card) -> void:
	if not selected_deck_view == $total_deck:
		return
	if card or (highlighted_card and highlighted_card.deck == g.player.total_deck):
		highlighted_card = card
