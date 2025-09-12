extends Control

class_name TestTextBox

@onready var label_node:DialogueLabel = %label

@onready var dlg_to_show:DialogueResource = load("res://dlg/dlg_test.dialogue")
var current_line:DialogueLine = null

func _ready() -> void:
	show_next_line()
	
func show_next_line():
	if not current_line:
		current_line = await dlg_to_show.get_next_dialogue_line("start")
	else:
		current_line = await dlg_to_show.get_next_dialogue_line(current_line.next_id)
	
	label_node.dialogue_line = current_line
	label_node.type_out()

func _input(ev: InputEvent) -> void:
	if ev.is_action_pressed("a"):
		show_next_line()

#func _on_label_finished_typing() -> void:
	
