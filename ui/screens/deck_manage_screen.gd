extends Screen

class_name DeckManageScreen

var selected_deck_view:ListDeckView

func _ready() -> void:
	super()
	%deck.deck = g.player.deck
	%total_deck.deck = g.player.total_deck
	
	switch_selected_deck_view()
	
func _input(ev: InputEvent) -> void:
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
