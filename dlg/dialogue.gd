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
		text_resource = DialogueManager.create_resource_from_text("~ st\n%s" % text)
	else:
		text_resource = text
	return text_resource

class GameState:
	var player_name:String = g.player_name

## Set the global text box text
func set_text(text):
	#print("setting: ",text)
	Sound.play("talk")
	var text_resource = as_res(text)
	

	g.player.queued_facing_dirs.clear()
			
		
	g.text_box.start(text_resource, "", [GameState.new()])
	
	# Since g.text_box not set on _ready
	if not g.text_box.dialogue_ended.is_connected(_on_text_box_dialogue_ended):
		g.text_box.dialogue_ended.connect(_on_text_box_dialogue_ended)
	
func _on_text_box_dialogue_ended(res:DialogueResource):
	waiting_for_end = res
	_on_finished_waiting_for_input(res)
	#if not g.main.text_box.is_waiting_for_input:
	#	_on_finished_waiting_for_input(res)
	#else:
	#	DialogueManager.dialogue_ended.connect(_on_finished_waiting_for_input, CONNECT_ONE_SHOT)
	#	var panic_tween:Tween = create_tween()
	#	panic_tween.tween_interval(2.0)
	#	panic_tween.tween_callback(_on_panic_tween_ended)
	
var waiting_for_end:DialogueResource = null
func _on_panic_tween_ended():
	if waiting_for_end:
		var tb = g.main.text_box
		#_on_finished_waiting_for_input(waiting_for_end)
	
func _on_finished_waiting_for_input(res:DialogueResource):
	#print("finished ",res," ",res.resource_path if res else "---")
	waiting_for_end = null
	if res:
		if "dlg_cat_" in res.resource_path:
			cat_convo_ended.emit(g.last_cat_convo)
		
	if text_queue:
		set_text(text_queue.pop_front())
	
## Setup some text to be set in the global text box once it becomes available
func queue_text(text):
	if text_queue or g.text_box.resource:
		text_queue.append( as_res(text) )
	else:
		set_text( as_res(text) )
		
## Setup text but only if the tutorial is occuring and a flag hasn't been set
func queue_tut_text(flag_key:String, text):
	if not g.show_tutorial:
		return
	if not flag_key or g.gs_flag(flag_key):
		return
	queue_text(text)
	
## Starts dialogue with THE FELINE
func talk_to_cat(convo_name:String):
	g.last_cat_convo = convo_name
	queue_text(load("res://dlg/dlg_cat_%s.dialogue" % convo_name))
signal cat_convo_ended(convo_name:String)
	
## Gives the player the specified Card and tells them
func give_card(card:Card) -> String:
	var current_named_cards:Array = g.player.total_deck.cards_dict.get(card.suit_card_name, [])
	var old_card_count:int = current_named_cards.size()
	var card_inc_text:String = "( %d -> %d )" % [old_card_count, old_card_count+1] 
	
	var text:String = "Got %s. %s" % [card.suit_card_name, card_inc_text]
	
	queue_text(text)
	g.player.total_deck.try_add_card(card)
	if not g.gs_flag("got_card"): Dlg.queue_text(load("res://dlg/dlg_get_card.dialogue"))
	return text
	
## Givers the player the specified Item and tells them
func give_item(item:Item) -> String:
	var old_item_count:int = g.player.inventory.amount_from_name(item.item_name)
	var item_inc_text:String = "( %d -> %d )" % [old_item_count, old_item_count+item.amount] 
	
	var text:String = "Got %s. %s" % [item.item_name, item_inc_text]
	
	queue_text(text)
	g.player.inventory.try_add_item(item)
	
	if item.item_name == "Key":
		if not g.gs_flag("got_key"): Dlg.queue_text(load("res://dlg/dlg_get_key.dialogue"))
	return text
	
## Give the Player a certain amount of money
func give_money(amount:float) -> String:
	g.player.change_money(amount)
	var text:String = "Got %s%d. You now have %s%d." % [g.CUR,amount, g.CUR,g.player.money]
	queue_text(text)
	Sound.play("coin")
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
	var details = "HP:%d(%+d)\\nLUCK:%d(%+d)\\MAX CARDS:%d(%+d)" % [
		g.player_combatant.max_health, level.max_health_inc,
		g.player_combatant.max_luck, level.max_luck_inc,
		g.player.deck.max_cards, level.max_deck_size_inc]
	text += "\n%s" % details
	return text
			
## Restore all Player health
func restore_health() -> String:
	var text:String = "HP fully restored."
	g.player_combatant.change_health(g.player_combatant.max_health - g.player_combatant.health)
	queue_text(text)
	return text
	
## Restore all Player luck
func restore_luck() -> String:
	var text:String = "LUCK fully restored."
	g.player_combatant.change_luck(g.player_combatant.max_luck - g.player_combatant.luck)
	queue_text(text)
	return text
	
## Try to unlock/open a door
func try_open_door(door:Door) -> String:
	var text:String = ""
	if not door.locked:
		# Just open
		door.open()
		return text
	
	text = "The door was locked." if door.lock_count == 1 else "The door has %d locks" % door.lock_count
		
	var keys:int = g.player.inventory.amount_from_name(door.key_item_name)
	text += "\n"
	if keys:
		var used_keys:int = mini(keys, door.lock_count)
		var keys_item:Item = g.player.inventory.item_from_name(door.key_item_name)
		keys_item.change_amount(-used_keys)
		
		text += "Used a key." if used_keys == 1 else "Used %d keys" % used_keys
	
		door.lock_count -= used_keys
	else:
		text += "You need a key." if door.lock_count == 1 else "You need %d keys" % door.lock_count
		
	queue_text(text)
	return text
		
