extends Stage

class_name ChoicesStage

@export var choices:Array[String] = []
## Optional info related to each choice
@export var choices_data:Dictionary = {}
## Optional "Pretty" version of choice to display
@export var pretty_choices:Dictionary[int, String] = {}

@export var select_node_path:NodePath = g.order_view_list.get_path()
@export var select_node_pos:Vector2 = Vector2(0,0)

@export var header_text:String = ""

#TODO add while combining with DOTD
#var select_node:ChoiceSelect

var selected_choice:String = ""
## Emitted whenever choice_select node emits it's choice_selected signal
signal choice_selected(stage:ChoicesStage, choice:String, data:Variant)


func get_text() -> String:
	var s:String = ""
	if selected_choice:
		var i:int = choices.find(selected_choice)
		s = "Selected: %s" % pretty_choices[i]
	else:
		s = "Choose an option."
	return s


func _on_started(_stage: Stage) -> void:
	pass
	#TODO add while combining with DOTD
	#select_node = load("res://ui/choice_select.tscn").instantiate()
	#select_node.choices = choices
	#select_node.pretty_choices = pretty_choices
	#select_node.header_text = header_text
	
	#get_node(select_node_path).add_child(select_node)
	#select_node.position = select_node_pos
	
	#select_node.choice_selected.connect(_on_select_node_choice_selected)
	
func _on_select_node_choice_selected(choice:String):
	selected_choice = choice
	choice_selected.emit(self, choice, choices_data.get(choice, null))
	g.stage_manager.progress()
	
func should_end(inc_substage:int=0) -> bool:
	if super(inc_substage): return true
	if selected_choice:
		return true
	return false
