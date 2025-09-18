extends Control

class_name CombatantView

## Actual Combatant to show
@export var combatant:Combatant:set=_set_combatant
func _set_combatant(val:Combatant):
	if combatant:
		combatant.info_updated.disconnect(_on_combatant_info_updated)
		combatant.tree_exiting.disconnect(_on_combatant_tree_exiting)
	combatant = val
	if combatant:
		combatant.info_updated.connect(_on_combatant_info_updated)
		combatant.tree_exiting.connect(_on_combatant_tree_exiting)
	%status_effects.combatant = combatant
		
	update_info()
	
func _on_combatant_info_updated():
	update_info()
	
func _on_combatant_tree_exiting():
	if combatant.is_queued_for_deletion():
		combatant = null
	
func update_info():
	%health_bar.obj = combatant
	if not combatant:
		%name.visible = false
		%health_bar.visible = false
		%icon.visible = false
		return
		
	%name.visible = true
	%health_bar.visible = true
	%icon.visible = true
	%icon.texture = combatant.icon
	
	%name.text = combatant.combatant_name
	

	
func _draw() -> void:
	pass
