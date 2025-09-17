extends Node


var player:Player = null
var player_combatant:get=_get_player_combatant
func _get_player_combatant() -> PlayerCombatant:
	return player.combatant
## Global currency symbol
const CUR:String = "$"

signal player_ready(val:Player)
## Emitted via g.player.finish_die via DLg
signal player_died()

signal main_ready
signal reset
## Player Camera
var camera:Camera2D = null

var main:Main = null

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
	return g.current_screen as BattleScreen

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

func _ready() -> void:
	# Set in _ready (and don't use preload) instead of in declaration to prevent export issues
	default_tileset = load("res://res/gfx/ss_tiles.tres")
	default_tile_source = default_tileset.get_source_id(0)
	default_atlas_source = default_tileset.get_source(default_tile_source)

	setup.call_deferred()
