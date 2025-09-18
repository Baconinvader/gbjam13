extends CombatantView

class_name PlayerCombatantView

func _ready() -> void:
	combatant = g.player_combatant

func update_info():
	super()
	%name.visible = false
	%icon.visible = false
	
	
