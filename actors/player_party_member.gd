extends PartyMember

class_name PlayerPartyMember

var max_luck:float = 10.0
var luck:float = max_luck

func change_health(amount:float, cause:Object=null):
	var old_val:float = health
	super(amount, cause)
	if old_val <= health:
		Sound.play("heal", true)

func change_luck(amount:float):
	var old_val:float = luck
	info_updated.emit()
	luck += amount
	luck = clampf(luck, 0.0, max_luck)
	if old_val <= luck:
		Sound.play("heal", true)

## All potential player levels
@export var player_levels:Array[PlayerLevel] = []:set=_set_player_levels
func _set_player_levels(val:Array[PlayerLevel]):
	player_levels = val
	player_levels_dict.clear()
	for player_level:PlayerLevel in player_levels:
		player_levels_dict[player_level.level] = player_level
	
var player_levels_dict:Dictionary[int, PlayerLevel] = {}
	
## Used for upgrading health/luck over time
var level:PlayerLevel = null
## The next PlayerLevel the Player is aiming for, if any
var next_level:PlayerLevel:get=_get_next_level
func _get_next_level() -> PlayerLevel:
	if not level:
		return player_levels[0]
	return player_levels_dict.get(level.level+1)
		

## Used to track progress between levels
var experience:float = 0.0
	
## Handle level ups using Dlg
func change_experience(amount:float):
	experience += amount
	
func get_default_icon(small:bool=false) -> Texture2D:
	return null

func _ready() -> void:
	super()
	level = player_levels_dict[1]
