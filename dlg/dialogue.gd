extends Node

class_name Dialogue

## Queue of texts to show when global text box becomes available
var text_queue:Array[DialogueResource] = []:set=_set_text_queue
func _set_text_queue(val:Array[DialogueResource]):
	text_queue = val
	if text_queue:
		# Set immediately if possible
		if not g.text_box.resource:
			set_text(text_queue.pop_front())

## Converts text to DialogueResource if it's a String or keeps it if it already is one
func as_res(text) -> DialogueResource:
	var text_resource:DialogueResource
	if text is String:
		# Convert to resource
		text_resource = DialogueManager.create_resource_from_text("~ start\n%s" % text)
	else:
		text_resource = text
	return text_resource

## Set the global text box text
func set_text(text):
	var text_resource = as_res(text)
	g.text_box.start(text_resource, "")
	
	# Since g.text_box not set on _ready
	if not g.text_box.dialogue_ended.is_connected(_on_text_box_dialogue_ended):
		g.text_box.dialogue_ended.connect(_on_text_box_dialogue_ended)
	
func _on_text_box_dialogue_ended(_res:DialogueResource):
	if text_queue:
		set_text(text_queue.pop_front())
	
## Setup some text to be set in the global text box once it becomes available
func queue_text(text):
	if text_queue or g.text_box.resource:
		text_queue.append( as_res(text) )
	else:
		set_text( as_res(text) )
	
## Gives the player the specified card and tells them
func give_card(card:Card) -> String:
	var current_named_cards:Array = g.player.total_deck.cards_dict.get(card.card_name, [])
	var old_card_count:int = current_named_cards.size()
	var card_inc_text:String = "(%d -> %d)" % [old_card_count, old_card_count+1] 
	
	var text:String = "Got %s. %s" % [card.card_name, card_inc_text]
	
	queue_text(text)
	g.player.total_deck.try_add_card(card)
	return text
	
## Give the Player a certain amount of money
func give_money(amount:float) -> String:
	g.player.change_money(amount)
	var text:String = "Got %s%d. You now have %s%d." % [g.CUR,amount, g.CUR,g.player.money]
	queue_text(text)
	return text
	
## Give the Player a certain amount of exp and level them up if required
func give_exp(amount:float) -> String:
	var text:String = "Got %d experience." % amount
	g.player_combatant.change_experience(amount)
	var new_levels:Array[PlayerLevel] = []

	while g.player_combatant.next_level and g.player_combatant.experience > g.player_combatant.next_level.exp_to_get:
		g.player_combatant.next_level.apply()
		text += "\n%s" % get_level_up_text(g.player_combatant.level)
			
	if g.player_combatant.next_level:
		var remaining:float = g.player_combatant.next_level.exp_to_get - g.player_combatant.experience
		text += "\n%d to next level." % remaining
			
	queue_text(text)
	return text
			
func get_level_up_text(level:PlayerLevel) -> String:
	var text:String = "Progressed to level %d." % [level.level]
	var details = "HP: %d(%+d)\nLUCK: %d(%+d)\n DECK: %d(%+d)" % [
		g.player_combatant.max_health, level.max_health_inc,
		g.player_combatant.max_luck, level.max_luck_inc,
		g.player.deck.max_cards, level.max_deck_size_inc]
	text += "\n%s" % details
	return text
			
## Restore all Player health
func restore_health() -> String:
	var text:String = "Health restored."
	g.player_combatant.change_health(g.player_combatant.max_health - g.player_combatant.health)
	queue_text(text)
	return text
	
func test():
	print("hi!")
	
