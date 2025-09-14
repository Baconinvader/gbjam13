extends Node

class_name Dialogue


## Set the global text box text
func set_text(text, start="start"):
	var text_resource:DialogueResource
	if text is String:
		# Convert to resource
		text_resource = DialogueManager.create_resource_from_text("~ t\n%s" % text)
	else:
		text_resource = text
	g.text_box.start(text_resource, "")
	
## Gives the player the specified card and tells them
func give_card(card:Card):
	var current_named_cards:Array = g.player.total_deck.cards_dict.get(card.card_name, [])
	var old_card_count:int = current_named_cards.size()
	var card_inc_text:String = "(%d -> %d)" % [old_card_count, old_card_count+1] 
	
	var text:String = "Got %s. %s" % [card.card_name, card_inc_text]
	
	set_text(text)
	g.player.total_deck.try_add_card(card)
	
