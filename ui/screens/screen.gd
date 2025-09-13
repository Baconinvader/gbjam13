extends Control

class_name Screen

const SCREEN_BASE_PATH:String = "res://ui/screens/"

## Action to use to exit the screen, if any
@export var exit_action:String = "start"

func _ready() -> void:
	if g.current_screen:
		Err.warn("current_screen was already set when adding Screen %s" % self)
	g.current_screen = self
	
	
	
func _exit_tree() -> void:
	if g.current_screen == self:
		g.current_screen = null
	else:
		Err.warn("current_screen was not set to Screen %s when it was exiting screen" % self)

## Add to correct part of Main tree
func start(deferred:bool=false):
	if g.main.screen_base_node.get_child_count():
		Err.warn("Attempted to add Screeen %s, but main already had a Screen child" % self)
		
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
	
func _gui_input(ev: InputEvent) -> void:
	if exit_action and ev.is_action_pressed(exit_action):
		queue_free()
