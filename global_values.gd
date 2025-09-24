extends Node

class_name G

var player:Player = null
var player_combatant:get=_get_player_combatant
func _get_player_combatant() -> PlayerCombatant:
	return player.combatant if player else null
var player_name:String:get=_get_player_name
func _get_player_name() -> String:
	return player.combatant.combatant_name if player else "[Player]"
	
### Cat info
var last_cat_convo:String:
	get:
		return g.flags.get("last_cat_convo","")
	set(val):
		g.flags["last_cat_convo"] = val
var cat_name:String:
	get:
		return "Cat"

## Global currency symbol
const CUR:String = "$"

signal player_ready(val:Player)
## Emitted via g.player.finish_die via DLg
signal player_died()

signal main_ready
signal reset
signal save_loaded(dat:SaveData)

## Player Camera
var camera:Camera2D = null

var main:Main = null

## General game state flags
var flags:Dictionary[String,Variant] = {}#"got_deck":true}
## Get the flag value and then set it to true
func gs_flag(key:String):
	var val = flags.get(key, false)
	flags[key] = true
	return val

var show_tutorial:bool = false

var text_box:TextBox:
	get:
		return g.main.text_box

var current_screen:Screen = null:set=_set_current_screen
func _set_current_screen(val:Screen):
	var old_val:Screen = current_screen
	current_screen = val
	current_screen_set.emit(old_val)
## All Screens that are in the screen CanvasLayer
## Bottom-most should be current_screen
var screen_nodes:Array[Screen]:get=_get_screen_nodes
func _get_screen_nodes() -> Array[Screen]:
	var sn:Array[Screen] = []
	for node:Node in g.main.screen_base_node.get_children():
		if node is Screen and not node.is_queued_for_deletion():
			sn.append(node)
	return sn
	
signal current_screen_set(old_screen:Screen)
signal screen_added(screen:Screen)
signal screen_removed(screen:Screen)

const TW:int = 16
const TH:int = 16
const TS:Vector2 = Vector2(16,16)
const I_TS:Vector2 = Vector2(1.0/16.0, 1.0/16.0)
const TS_I:Vector2i = Vector2i(16,16)

var game_view_scale:float = 1.0

const WW:int = 160
const WH:int = 144
const START_WINDOW_SCALE:float = 5.0

enum PaletteColour {
	DARK_PURPLE = 0,
	PURPLE = 1,
	ORANGE = 2,
	YELLOW = 3
}

var palette:Array[Color] = [
	Color("300030"), #48, 0, 48 DARK PURPLE
	Color("602878"), # 96, 40, 120 PURPLE
	Color("F89020"), #248, 144, 32 ORANGE
	Color("F8F088") #248, 240, 136 YELLOW
	
]:set=_set_palette
func _set_palette(val:Array[Color]):
	palette = val
	#var theme:Theme = ProjectSettings.get_setting("gui/theme/custom")
	var def_theme:Theme = ThemeDB.get_project_theme()
	var tb_theme:Theme = load("res://res/text_box_theme.tres")
	for theme:Theme in [def_theme, tb_theme]:
		apply_palette_to_theme(theme, PaletteColour.DARK_PURPLE, PaletteColour.PURPLE)
	
	# Why doesn't this work smh
	var inv_theme:Theme = load("res://res/inv_text_theme.tres")
	for theme:Theme in [inv_theme]:
		apply_palette_to_theme(theme, PaletteColour.YELLOW, PaletteColour.ORANGE)

	RenderingServer.set_default_clear_color(get_palette_colour(G.PaletteColour.YELLOW))

func apply_palette_to_theme(theme:Theme,
	font_colour_index:PaletteColour=PaletteColour.DARK_PURPLE,
	font_outline_colour_index:PaletteColour=PaletteColour.PURPLE):
	
	for tn:String in theme.get_type_list(): #["Label", "RichTextLabel", "Button", "MarginContainer", "PanelContainer"]:
			# Label
			theme.set_color("font_color", tn, palette[font_colour_index])
			theme.set_color("font_outline_color", tn, palette[font_outline_colour_index])
			theme.set_color("font_shadow_color", tn, palette[font_outline_colour_index])
			
			theme.set_constant("shadow_offset_x", tn, 0)
			theme.set_constant("shadow_offset_y", tn, 0)
			theme.set_constant("shadow_outline_size", tn, 0)
			
			# Rich Text Label
			theme.set_color("default_color", tn, palette[font_colour_index])
			theme.set_color("selection_color", tn, palette[2])
			
			# Button
			theme.set_color("font_disabled_color", tn, palette[font_colour_index])
			theme.set_color("font_focus_color", tn, palette[font_colour_index])
			theme.set_color("font_hover_color", tn, palette[font_colour_index])
			
		
			for sbn:String in theme.get_stylebox_list(tn):
				var sb:StyleBox = theme.get_stylebox(sbn, tn)
				
				if sb is StyleBoxFlat:
					sb.corner_detail = 0
					sb.corner_radius_bottom_left = 0
					sb.corner_radius_bottom_right = 0
					sb.corner_radius_top_left = 0
					sb.corner_radius_top_right = 0
					sb.bg_color = palette[3]
					sb.border_color = palette[0]

func get_palette_colour(val):
	if val is int:
		return palette[val]
	if val is String:
		return palette[PaletteColour[val.to_upper()]]
	if val is Color:
		return palette[2] # TODO improve

var default_tileset:TileSet
var default_tile_source:int
var default_atlas_source:TileSetAtlasSource

## Setup in Main
var terrain_info_list:Array[TerrainInfo]
var terrain_info_dict:Dictionary

var empty_atlas_coords:Vector2i = Vector2i(-1,-1)

var default_edge_terrain:TerrainInfo = null
var default_wall_terrain:TerrainInfo = null
var default_path_terrain:TerrainInfo = null

var level:Level = null
var room:Room = null:get=_get_room
func _get_room() -> Room:
	if not level:
		return null
	return level.room
	
### MANAGERS
var battle_manager:BattleManager = null
var battle_screen:BattleScreen:get=_get_battle_screen
func _get_battle_screen() -> BattleScreen:
	return g.current_screen as BattleScreen if  is_instance_valid(g.current_screen) else null
var time_since_last_battle:float = 0.0

### SETTINGS
## Emitted whenever any of the volume variables are changed
signal vol_changed(vol_cat:String, old_val:float)
const MIN_VOL:float = 0.0
const MAX_VOL:float = 5.0
var music_volumes:Dictionary = {
	"level":0.5,
	"shop":0.5,
	"gameover":0.4,
	"start":0.4
}
## Name of track currently playing
var current_music_name:String = ""

## Volume mod of currently playing music track
var current_music_vol:float = 1.0

var master_vol:float = 1.0:set=_set_master_vol
func _set_master_vol(val:float):
	if master_vol != val:
		var old_val:float = master_vol
		master_vol = val
		vol_changed.emit("master", old_val)
var music_vol:float = 1.0:set=_set_music_vol
func _set_music_vol(val:float):
	if music_vol != val:
		var old_val:float = music_vol
		music_vol = val
		vol_changed.emit("music", old_val)
var sfx_vol:float=1.0:set=_set_sfx_vol
func _set_sfx_vol(val:float):
	if sfx_vol != val:
		var old_val:float = sfx_vol
		sfx_vol = val
		vol_changed.emit("sfx", old_val)


var player_deaths:float = 0
var finished_game:bool = false

func _on_screen_base_node_child_entered_tree(child:Node):
	if child is Screen:
		screen_added.emit(child as Screen)
		
func _on_screen_base_node_child_exiting_tree(child:Node):
	if child is Screen:
		screen_removed.emit(child as Screen)
		

## Setup anything that required Main to be ready
func setup():
	g.main.screen_base_node.child_entered_tree.connect(_on_screen_base_node_child_entered_tree)
	g.main.screen_base_node.child_exiting_tree.connect(_on_screen_base_node_child_exiting_tree)

	palette = palette

func _ready() -> void:
	# Set in _ready (and don't use preload) instead of in declaration to prevent export issues
	default_tileset = load("res://res/gfx/ss_tiles.tres")
	default_tile_source = default_tileset.get_source_id(0)
	default_atlas_source = default_tileset.get_source(default_tile_source)
	

	setup.call_deferred()
