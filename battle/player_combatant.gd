extends Combatant

class_name PlayerCombatant

var max_luck:float = 10.0
var luck:float = max_luck

func _input(ev: InputEvent) -> void:
	if not g.battle_screen or g.battle_manager.current != self:
		return

	if ev.is_action_pressed("b"):
		if not g.battle_screen.drawn_cards:
			g.battle_screen.draw_new_cards()
		
func _on_battle_started():
	super()
	g.battle_screen.turn_card_set.connect(_on_battle_screen_turn_card_set)
	g.battle_manager.ended.connect(_on_battle_manager_ended, CONNECT_ONE_SHOT)
	
	
func _on_battle_screen_turn_card_set(card:Card):
	# TODO add card use before end
	turn_ended.emit(self)
	
func _on_battle_manager_ended(_winning_side:String):
	pass
	
			
func do_turn():
	pass
