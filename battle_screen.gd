extends Screen

class_name BattleScreen

@export var battle_handler:BattleHandler:
	get():
		return %battle_view.battle_handler
	set(val):
		%battle_view.battle_handler = val
