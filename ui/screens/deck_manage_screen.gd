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
	var held:int = g.player.deck.cards_dict.get(highlighted_card.suit_card_name,[]).size()
	var have:int = g.player.total_deck.cards_dict.get(highlighted_card.suit_card_name,[]).size() + held
	
	var index:int = selected_deck_view.highlighted_index
	var views_size:int = selected_deck_view.list_view.card_views.size()
	var index_text:String = "Card: %d/%d" % [index+1, views_size]
	
	var compare_text:String = "%s\n\nHeld:x%d\nHave:x%d" % [index_text,held,have]
	if selected_deck.cards_dict.get(highlighted_card.suit_card_name):
		compare_text += "\n\nA - Move"
	compare_text += "\nSEL - Exit"
	%amount_compare.text = compare_text

func _ready() -> void:
	super()
	%deck.deck = g.player.deck
	%total_deck.deck = g.player.total_deck
	
	g.player.deck.organise_by_name()
	g.player.total_deck.organise_by_name()
	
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
	if %deck.deck.cards.size() <= 4:
		Sound.play("fail")
		return
		
	var card_i:int = %deck.deck.cards.find(card)
	
	var res = %deck.deck.move_card(card, %total_deck.deck)
	if not res:
		Err.err("Failed to move Card %s from deck")
		return
		
	# Update total deck
	make_effect("card_down_effect", get_effect_marker_pos("from_deck")  )
	%total_deck.deck.organise_by_name()	
	%total_deck.highlighted_card = card

	# Try to highlight next card in deck
	if card_i >= %deck.deck.cards.size():
		card_i = %deck.deck.cards.size()-1
	if card_i > -1:
		var next_card:Card = %deck.deck.cards[card_i]
		%deck.highlighted_card = next_card
	

func _on_total_deck_card_selected(card: Card) -> void:
	var card_i:int = %total_deck.deck.cards.find(card)
	
	var res = %total_deck.deck.move_card(card, %deck.deck)
	if not res:
		Err.err("Failed to move Card %s from total_deck")
		return
		
	make_effect("card_up_effect", get_effect_marker_pos("from_total")  )
	%deck.deck.organise_by_name()
	%deck.highlighted_card = card
	
	# Try to highlight next card in deck
	if card_i >= %total_deck.deck.cards.size():
		card_i = %total_deck.deck.cards.size()-1
	if card_i > -1:
		var next_card:Card = %total_deck.deck.cards[card_i]
		%total_deck.highlighted_card = next_card

		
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
