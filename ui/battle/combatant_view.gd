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
	
@export var show_name:bool = true:
	set(val):
		show_name = val
		if is_node_ready(): update_info()
@export var show_health_bar:bool = true:
	set(val):
		show_health_bar= val
		if is_node_ready(): update_info()
@export var show_icon:bool = true:
	set(val):
		show_icon = val
		if is_node_ready(): update_info()
		
## If set, uses the small (overworld) version of combatant icon
@export var use_combatant_small_icon:bool = false:
	set(val):
		use_combatant_small_icon = val
		if is_node_ready(): update_info()
	
func _on_combatant_info_updated():
	update_info()
	
func _on_combatant_tree_exiting():
	if combatant.is_queued_for_deletion():
		combatant = null
	
func update_info():
	
	if not combatant:
		%name.visible = false
		%health_bar.visible = false
		%icon.visible = false
		return
		
	%name.visible = show_name
	%health_bar.visible = show_health_bar
	%icon.visible = show_icon
	
	if show_icon: %icon.texture = combatant.small_icon if use_combatant_small_icon else combatant.icon
	if show_name: %name.text = combatant.combatant_name
	if show_health_bar: %health_bar.obj = combatant
	

	
func _draw() -> void:
	pass
