extends Control

class_name Screen

const SCREEN_BASE_PATH:String = "res://ui/screens/"

## If set, main game paused while this Screen is active.
## Checked in main
@export var disable_game_processing:bool = true

## If set, Screens behind this Screen while this Screen is active.
## Checked in main
@export var disable_screen_processing:bool = false

## If set, next button initially disabled and then set enabled on the next frame
@export var prevent_immediate_next_press:bool = true

## If set, game and game_ui nodes hidden when this Screen is active
@export var hide_game_ui:bool = true

## If set, this screen will automatically exit if other Screens
## with trigger_leave_if_new_screen_added added
@export var leave_if_new_screen_added:bool = false

## Causes leave_if_new_screen_added Screens to leave when this Screen added
@export var trigger_leave_if_new_screen_added:bool = true

## If set, allows PauseScreen to be added while on this screen
@export var can_pause:bool = true

## Action to use to exit the screen, if any
@export var exit_action:String = "start"

## If set, determines what music to play when made current
@export var music_name:String = ""

## If set, sound played when leaving screen
@export var exit_sound_name:String = "screen_exit"

@export var free_on_save_loaded:bool = true


## Emitted when leaving begins
signal leaving(screen:Screen)
## Emitted when leaving finished
signal left(screen:Screen)

## Whether this Screen is g.current_screen
var current:bool = false:set=_set_current
func _set_current(val:bool):
	current = val
	if current:
		process_mode = Node.PROCESS_MODE_INHERIT
		if music_name and Sound.current_music_name != music_name: Sound.play_music(music_name)
	else:
		process_mode = Node.PROCESS_MODE_DISABLED
		if music_name and Sound.current_music_name == music_name: Sound.stop_music()

func _ready() -> void:
	#if g.current_screen:
	#	Err.warn("current_screen was already set when adding Screen %s" % self)
	if g.current_screen:
		g.current_screen.current = false
	g.current_screen = self
	current = true	
	
	
	
func _exit_tree() -> void:
	leaving.emit(self)
	if g.current_screen == self:
		
		current = false

		var screen_nodes:Array[Screen] = g.screen_nodes
		if screen_nodes:
			var new_current:Screen = screen_nodes[-1]
			new_current.current = true
			g.current_screen = new_current
		else:
			g.current_screen = null
		left.emit(self)
	elif current:
		Err.err("current set for Screen %s, but current_screen was %s" % [self, g.current_screen])
		
## Add to correct part of Main tree,
## prefer to call via Main.start_screen
func start(_deferred:bool=false):
	#if g.main.screen_base_node.get_child_count():
	#	Err.warn("Attempted to add Screeen %s, but main already had a Screen child" % self)
	#if deferred:
	#	g.main.screen_base_node.add_child.call_deferred(self)
	#else:
	#	g.main.screen_base_node.add_child(self)
		
	g.save_loaded.connect(_on_save_loaded)
	
func _on_save_loaded(_dat:SaveData):
	if free_on_save_loaded:
		queue_free()
		
## Get a position to create an Effect at given a name
func get_effect_marker_pos(marker_name:String) -> Vector2:
	var marker_node_path:String = "marker_%s" % marker_name
	var marker_node:Marker2D = %effects.get_node_or_null(marker_node_path)
	if not marker_node:
		Err.err("Unable to find effect Marker at path %s in Screen %s" % [marker_node_path, self])
		return Vector2.ZERO
	return marker_node.position
		
		
## Add a graphical effect
func make_effect(frames_name:String, pos:Vector2, parent:Node=null, move_vec:Vector2=Vector2(0,0), lifetime:float=-1.0) -> Effect:
	return Effect.make_effect(frames_name, pos, parent if parent else %effects, move_vec,  lifetime)
	
func make_text_effect(text:String, colour_index:G.PaletteColour, pos:Vector2, parent:Node=null, move_vec:Vector2=Vector2(0,-24.0), lifetime:float=0.6):
	return Effect.make_text_effect(text, colour_index, pos, parent if parent else %effects, move_vec, lifetime)

	
	
func _input(ev: InputEvent) -> void:
	if current and exit_action and ev.is_action_pressed(exit_action):
		get_viewport().set_input_as_handled()
		queue_free()
		
	
	
func _on_tree_exited() -> void:
	if exit_sound_name:
		Sound.play(exit_sound_name)
