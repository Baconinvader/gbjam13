extends Control

class_name StatusEffectListView

@export var combatant:Combatant:set=_set_combatant
func _set_combatant(val:Combatant):
	if combatant:
		combatant.status_effects_changed.disconnect(_on_combatant_status_effects_changed)
	combatant = val
	if combatant:
		combatant.status_effects_changed.connect(_on_combatant_status_effects_changed)
	
	
	if not is_node_ready():
		return
		
	
	for child:Node in status_effect_views_node.get_children():
		var status_effect_view:StatusEffectView = child as StatusEffectView
		if status_effect_view:
			status_effect_view.combatant = combatant
	update_info()
	

## The list node status effect to add view to. Don't change after _ready called
var status_effect_views_node_path:NodePath = "hor_status_effect_views"
## Whether or not to show effect views in a hbox or vbox
@export var horizontal:bool = true

@onready var status_effect_views_node:BoxContainer = get_node(status_effect_views_node_path)
	
@export var status_effect_view_scene:PackedScene = preload("res://ui/battle/status_effects/status_effect_view.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_info()
	combatant = combatant
	
## Get all children of the StatusEffectListView that are StatusEffectViews
func get_view_nodes() -> Array[StatusEffectView]:
	var views:Array[StatusEffectView] = []
	
	for node:Node in status_effect_views_node.get_children():
		var item_view := node as StatusEffectView
		if item_view:
			views.append(item_view)
				
	return views
	
func update_info():
	if horizontal:
		status_effect_views_node_path = NodePath("hor_status_effect_views")
	else:
		status_effect_views_node_path = NodePath("vert_status_effect_views")
	status_effect_views_node = get_node(status_effect_views_node_path)
		
	var existing_views := get_view_nodes()
	
	# Clear if no combatant
	var view_count:int = 0
	if not combatant:
		for item_view:StatusEffectView in existing_views:
			item_view.queue_free()
	else:
		var new_views:Array[StatusEffectView] = []

		# Create new views for added effects
		for status_effect:StatusEffect in combatant.status_effects:
			if not get_view_of_name(status_effect.status_effect_name):
				var status_effect_view:StatusEffectView = status_effect_view_scene.instantiate()
				status_effect_view.status_effect_name = status_effect.status_effect_name
				status_effect_view.combatant = combatant
				status_effect_view.status_effect_name = status_effect.status_effect_name
				new_views.append(status_effect_view)
				view_count += 1
				
		# Remove views with no effect
		for view:StatusEffectView in existing_views:
			if not view.first_status_effect:
				view.queue_free()
			else:
				view_count += 1
			
		# Add new views
		for status_effect_view:StatusEffectView in new_views:
			status_effect_views_node.add_child(status_effect_view)

	
	
## Get the firstStatusEffectView of an status_effect with a set name, if one exists
func get_view_of_name(status_effect_name:String) -> StatusEffectView:
	for node:Node in status_effect_views_node.get_children():
		var status_effect_view := node as StatusEffectView
		if status_effect_view:
			if status_effect_view.status_effect_name == status_effect_name:
				return status_effect_view
	return null
		
func _on_combatant_status_effects_changed(_added_effect:StatusEffect, _removed_effect:StatusEffect):
	update_info()
	
