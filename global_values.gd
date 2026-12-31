extends Node

class_name G

## Global currency symbol
const CUR:String = "$"


var player:Player = null
var player_party_member:get=_get_player_party_member
func _get_player_party_member() -> PlayerPartyMember:
	return player.party_member if player else null
var player_name:String:get=_get_player_name
func _get_player_name() -> String:
	return player.party_member.combatant_name if player else "[Player]"
	
signal player_ready(val:Player)
## Emitted via g.player.finish_die via DLg
signal player_died()
signal main_ready
var is_main_ready:bool = false

signal reset

## Emitted during game over
signal game_over

## Emitted when game has been won
signal game_won
## Set when the game has been completed
var has_finished_game:bool = false


signal save_loaded(dat:SaveData)

## Player Camera
var camera:Camera2D = null

var main:Main = null

## General game state flags
var flags:Dictionary[String,Variant] = {

}
## Get the flag value and then set it to true
func gs_flag(key:String):
	var val = flags.get(key, false)
	flags[key] = true
	return val

var show_tutorial:bool = false

var text_box:TextBox:
	get:
		return main.text_box

var order_view_list:OrderViewList = null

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

## Whether or not to apply post process and HUD colouring
const PALETTE_ENABLED:bool = false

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
	if not PALETTE_ENABLED:
		return
		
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
	
	if not PALETTE_ENABLED:
		Err.warn("apply_palette_to_theme called when palette not enabled")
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
	
## Emitted whenever level set/reset
signal level_reset(old_level:Level)
	
#region Actors

var party:Party = null

## Whether or not we should be currently handling stages
var using_stages:bool:
	get():
		if g.current_screen is ActorsScreen:
			return true
		elif g.stage_manager.stage_list:
			return true
		return false
		
#endregion
	
#region Manager

### MANAGERS 
var stage_manager:StageManager = null

var order_manager:OrderManager = null



#var battle_manager:BattleManager = null
#var battle_screen:BattleScreen:get=_get_battle_screen
#func _get_battle_screen() -> BattleScreen:
#	return g.current_screen as BattleScreen if  is_instance_valid(g.current_screen) else null
#var time_since_last_battle:float = 0.0

#endregion

#region Sound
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
var music_vol:float = 0.1:set=_set_music_vol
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
#endregion

var player_deaths:float = 0
var finished_game:bool = false

func _on_screen_base_node_child_entered_tree(child:Node):
	if child is Screen:
		screen_added.emit(child as Screen)
		
func _on_screen_base_node_child_exiting_tree(child:Node):
	if child is Screen:
		screen_removed.emit(child as Screen)
		

#region Utils

## For use with node_from_name
enum NameType {
	STAGE,
	ORDER,
	ITEM,
	ENEMY
}

## For damage calculations
enum DamageType {
	MISC,
	BLUNT,
	SHARP,
	ENERGY,
	FIRE,
	COLD
}


func scene_path_from_name(node_name:String, node_type:NameType) -> String:
	var base:String = ""
	match node_type:
		NameType.ITEM:
			base = Item.ITEM_BASE_PATH
		NameType.ENEMY:
			base = Enemy.ENEMY_BASE_PATH
		NameType.STAGE:
			base = Stage.BASE_STAGE_PATH
		NameType.ORDER:
			base = Order.BASE_ORDER_PATH
	
	var scene_path:String = "%s%s.tscn" % [base, node_name]
	
	return scene_path

## Load and instantiate a PackedScene from a name
func node_from_name(node_name:String, node_type:NameType) -> Node:
	var scene_path:String = scene_path_from_name(node_name, node_type)
	if not ResourceLoader.exists(scene_path):
		Err.err("No Scene (%s) found with scene path %s" % [node_type, scene_path] )
		return null
		
	var node_scene:PackedScene = load(scene_path)
	
	var node = node_scene.instantiate()
	
	match node_type:
		NameType.ITEM:
			return node as Item
		NameType.ENEMY:
			return node as Enemy
			
	
	return node
#endregion

## Setup anything that required Main to be ready
func setup():
	g.main.screen_base_node.child_entered_tree.connect(_on_screen_base_node_child_entered_tree)
	g.main.screen_base_node.child_exiting_tree.connect(_on_screen_base_node_child_exiting_tree)

	default_tileset = load("res://res/gfx/ss_tiles.tres")
	default_tile_source = default_tileset.get_source_id(0)
	default_atlas_source = default_tileset.get_source(default_tile_source)
	

	palette = palette

func _ready() -> void:
	if is_main_ready:
		setup()
	else:
		main_ready.connect(setup, CONNECT_ONE_SHOT)
	#setup.call_deferred()
