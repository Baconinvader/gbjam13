extends Node

class_name Main

@onready var game_node:CanvasLayer = $game
@onready var ui_node:CanvasLayer = $ui

## Holds the current Screen, if any
@onready var screen_base_node:Node = $ui/screen

@onready var post_process_node:CanvasLayer = $post_process

var old_window_size:Vector2 = DisplayServer.window_get_size()
@onready var default_window_size:Vector2 = Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height")) #DisplayServer.window_get_size()

@onready var text_box:TextBox = %main_text_box
@onready var player_hud:PlayerHUD = %player_hud

func _ready():
	g.main = self
	
	g.stage_manager = %stage_manager
	g.order_manager = %order_manager
	
	g.party = %party
	g.party.setup_members()
	
	g.terrain_info_list = []
	g.terrain_info_dict = {}
	
	g.default_edge_terrain = add_terrain("terrain_edge", "edge_props")
	g.default_path_terrain = add_terrain("terrain_path", "path_props")
	g.default_wall_terrain = add_terrain("terrain_wall", "wall_props")
	add_terrain("terrain_wall_2", "wall_props")
	add_terrain("terrain_path_2", "path_props")
	
	get_window().size = Vector2i(g.WW * g.START_WINDOW_SCALE, g.WH * g.START_WINDOW_SCALE)

	var player:Player = load("res://ent/creature/player.tscn").instantiate()
	g.player = player
	take_player() # So it's ready
	
	g.reset.connect(_on_reset)
	
	Settings.load_settings()
	
	g.main_ready.emit()
	g.is_main_ready = true

	var start_screen:StartScreen = g.main.start_screen(load("res://ui/screens/start_screen.tscn"))
	
	if g.PALETTE_ENABLED:
		var mat:ShaderMaterial = %pp_rect.material
		if mat:
			for i in 4:
				var col:Color = g.get_palette_colour(i)
				var vec4:Vector4 = Vector4(col.r, col.g, col.b, col.a)
				mat.set_shader_parameter("out_colour%d" % (i+1), vec4)
			#text_box.start(load("res://dlg/dlg_test.dialogue"), "start")
	
	
# Start a new screen e.g. transition screen
func start_screen(screen_scene:PackedScene, deferred:bool=false) -> Screen:
	var screen:Screen = screen_scene.instantiate()
	screen.left.connect(_on_screen_left, CONNECT_ONE_SHOT)
	
	
	if screen.trigger_leave_if_new_screen_added:
		var screen_children:Array[Node] = screen_base_node.get_children()
		var existing_screen:Screen
		for child:Node in screen_children:
			existing_screen = child as Screen
			if not existing_screen:
				continue
			elif existing_screen.leave_if_new_screen_added:
				if deferred:
					existing_screen.leave_screen.call_deferred()
				else:
					existing_screen.leave_screen()
				
	if deferred:
		screen_base_node.add_child.call_deferred(screen)
	else:
		screen_base_node.add_child(screen)

	screen.start(deferred)
	
	if deferred:
		update_screens.call_deferred()
	else:
		update_screens()
	return screen
	
func _on_screen_left(screen:Screen):
	update_screens(screen)
	
## Handle any side-effects that occur as a result of screens being added/removed
func update_screens(ending_screen:Screen=null):
	var rem_screen_count:int = 0
	var do_pause_game:bool = false
	var do_pause_screen:bool = false
	var do_hide_game_ui:bool = false

	var reversed_children:Array[Node] = screen_base_node.get_children()
	reversed_children.reverse()
	for node:Node in reversed_children:
		if node.is_queued_for_deletion():
			continue
		var screen_node := node as Screen
		if not screen_node:
			continue
		
		if screen_node == ending_screen:
			continue


		# If do_pause_screen set by a Screen in front, disable Screens behind
		rem_screen_count += 1
		if do_pause_screen:
			screen_node.process_mode = Node.PROCESS_MODE_DISABLED
		else:
			screen_node.process_mode = Node.PROCESS_MODE_INHERIT
		
		if screen_node.disable_game_processing:
			do_pause_screen = true
		if screen_node.disable_screen_processing:
			do_pause_game = true
		if screen_node.hide_game_ui:
			do_hide_game_ui = true
		
		
	if do_pause_game:
		%game.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		%game.process_mode = Node.PROCESS_MODE_INHERIT
		

	if not do_hide_game_ui:
		%game.visible = true
	else:
		%game.visible = false

	
	
func _on_reset():
	
	#while g.current_screen and is_instance_valid(g.current_screen) and not g.current_screen.is_queued_for_deletion():
	#	g.current_screen.free()
	
	var old_process_locks:int
	var had_level:bool = false
	if g.level:
		take_player()
		old_process_locks = g.level.process_locks
		delete_level()
		
	update_player()
	create_or_update_level()
	if had_level:
		g.level.process_locks = old_process_locks
	
# Used to reparent the player to stop it from being freed
func take_player():
	if g.player.get_parent():
		g.player.get_parent().remove_child(g.player)
		$player_temp.add_child(g.player)
		#g.player.owner = $player_temp
		#g.player.reparent($player_temp)
	else:
		$player_temp.add_child(g.player)
	g.player.process_mode = Node.PROCESS_MODE_DISABLED
	g.player.facing_dir = g.player.facing_dir
	
func update_player():
	create_or_update_level()
	
	g.player.emit_tile_changed_on_room_set = false
	g.room.add_entity(g.player)
	g.player.emit_tile_changed_on_room_set = true
	
	g.player.position = g.room.player_spawn_pos
	g.player.tile_pos = g.player.tile_pos
	return g.player
	
func delete_level():
	if g.level:
		g.level.free()
		g.level = null
	
func create_level() -> Level:
		
	var level:Level = load("res://level/level.tscn").instantiate()
	game_node.add_child(level) # Calls Level.setup
	game_node.move_child(level, 0)
	return level
	
func create_or_update_level():
	var level:Level = null
	for child:Node in game_node.get_children():
		if child is Level:
			level = child
			break
			
	if not level:
		level = create_level()
		
	g.level = level
	
	
	
## Utility function for setting up TerrainInfos
func add_terrain(terrain_name:String, props_name:String, tile_type:TileProps.TileType=TileProps.TileType.ANY) -> TerrainInfo:
	var new_terrain:TerrainInfo = TerrainInfo.make_terrain_info_from_name(terrain_name, props_name, g.default_tileset, tile_type)
	
	g.terrain_info_list.append(new_terrain)
	g.terrain_info_dict[terrain_name] = new_terrain
	
	return new_terrain
	
func _physics_process(_delta: float) -> void:
	var window_size:Vector2 = DisplayServer.window_get_size()
	if old_window_size != window_size:
		update_game_viewport_scale(window_size)
		
# Scale game CanvasLayer if required
func update_game_viewport_scale(window_size:Vector2):
	old_window_size = window_size
	
	var window_scale:Vector2 = (window_size / default_window_size) * g.game_view_scale
	#game_node.follow_viewport_scale = g.game_view_scale#maxf(1.0, maxf(window_scale.x, window_scale.y))

	#var ui_scale_vec:Vector2 = Vector2.ONE#window_size / default_window_size
	#game_ui.scale = ui_scale_vec  # (ui_scale_vec / game.follow_viewport_scale) * g.game_view_scale #max(1.0, maxf(window_scale.x, window_scale.y))
	post_process_node.scale = window_scale
