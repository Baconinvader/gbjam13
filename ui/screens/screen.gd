extends Control

class_name Screen

const SCREEN_BASE_PATH:String = "res://ui/screens/"

## Action to use to exit the screen, if any
@export var exit_action:String = "start"

## Whether this Screen is g.current_screen
var current:bool = false

func _ready() -> void:
	#if g.current_screen:
	#	Err.warn("current_screen was already set when adding Screen %s" % self)
	if g.current_screen:
		g.current_screen.current = false
	g.current_screen = self
	current = true	
	
	
	
func _exit_tree() -> void:
	if g.current_screen == self:
		
		current = false

		var screen_nodes:Array[Screen] = g.screen_nodes
		if screen_nodes:
			var new_current:Screen = screen_nodes[-1]
			new_current.current = true
			g.current_screen = new_current
		else:
			g.current_screen = null
	elif current:
		Err.err("current set for Screen %s, but current_screen was %s" % [self, g.current_screen])
		
## Add to correct part of Main tree
func start(deferred:bool=false):
	#if g.main.screen_base_node.get_child_count():
	#	Err.warn("Attempted to add Screeen %s, but main already had a Screen child" % self)

		
	if deferred:
		g.main.screen_base_node.add_child.call_deferred(self)
	else:
		g.main.screen_base_node.add_child(self)
		
	
	

## Create a Screen node from name
static func create_from_name(screen_name:String) -> Screen:
	var screen_path:String = "%s%s.tscn" % [SCREEN_BASE_PATH, screen_name]
	if not ResourceLoader.exists(screen_path):
		Err.err("No Screen found with path %s " % screen_path)
		return
		
	var screen_scene:PackedScene = load(screen_path)
	var screen_node:Screen = screen_scene.instantiate()
	
	return screen_node
	
func _input(ev: InputEvent) -> void:
	if current and exit_action and ev.is_action_pressed(exit_action):
		queue_free()
		get_viewport().set_input_as_handled()
		
		
