extends Node

class_name Card

const CARD_BASE_PATH:String = "res://card/"
const CARD_ICON_BASE_PATH:String = "res://res/gfx/card/icons/"
static var next_card_id:int = 0



@export var card_name:String = "Blank Card":set=_set_card_name
func _set_card_name(val:String):
	card_name = val
	short_name = get_short_name()
	
## If set, overrides the auto-generates short name for this Card
@export var short_name_override:String = "":set=_set_short_name_override
func _set_short_name_override(val:String):
	short_name_override = val
	short_name = get_short_name()
	
## Abbreviated Card name that takes up less space.
## Cached and updated when required
var short_name:String

## Get the name (not the full path) of the .tscn file (exc. suffix) of this Card
var scene_name:String:get=_get_scene_name
func _get_scene_name() -> String:
	var s_path:String = scene_file_path
	s_path = s_path.trim_prefix(CARD_BASE_PATH)
	s_path = s_path.trim_suffix(".tscn")
	return s_path
	
func get_short_name() -> String:
	if short_name_override: return short_name_override
	var s:String = ""
	var words:Array = Array(card_name.split(" ", false))
	for word:String in words.duplicate():
		if word.to_lower() == "card":
			words.erase(word)
	if words.size() > 2:
		for i in words.size()-2:
			words[i] = words[i][0]+"."
	s += "".join(words)
			
	return s

@export_enum("skull", "heart", "blade", "shield" ) var suit:String = "skull":set=_set_suit
func _set_suit(val:String):
	suit = val
	suit_card_name = get_suit_card_name()

## Version of Card name based off of suit.
## Cached and updated when required
@export var suit_card_name:String = ""
func get_suit_card_name() -> String:
	return "%d Of %ss" % [base_use_cost, suit.capitalize()]

## If set, overrides the default icon taken from res/gfx/card/icons
@export var icon_override:Texture2D=null:set=_set_icon_override
func _set_icon_override(val:Texture2D):
	icon_override = val
	if icon_override:
		icon = icon_override
	else:
		icon = get_default_icon()
## Icon used for this card
var icon:Texture2D


## If set, overrides the default small icon taken from res/gfx/card/icons
@export var small_icon_override:Texture2D=null:set=_set_small_icon_override
func _set_small_icon_override(val:Texture2D):
	small_icon_override = val
	if small_icon_override:
		small_icon = small_icon_override
	else:
		small_icon = get_default_icon(true)
## Smaller version of icon
var small_icon:Texture2D

@export_multiline var description:String = "DESC"

@export var base_use_cost:int = 1:set=_set_base_use_cost
func _set_base_use_cost(val:int):
	base_use_cost = val
	suit_card_name = get_suit_card_name()
	
var use_cost:get=_get_use_cost
func _get_use_cost() -> int:
	return base_use_cost
	
## Money required to buy in shop
@export var buy_cost:int = 5
## Whether the Player can buy this card
func can_buy() -> bool:
	if g.player.money < buy_cost: return false
	return true
	
## If set, name of effect frames to create when card used
@export var effect_name:String = "card_downright_effect"
## If set, name of marker used to position Effect
@export var effect_marker_name:String = "enemy"

## Unique ID for this specific Card instance
var card_id:int
func _init() -> void:
	card_id = next_card_id
	next_card_id += 1
	
## Deck currently managing this card, if any
var deck:Deck = null

## Use over player_combatant directly in case we need to make changes in future
var user:Combatant:get=_get_user
func _get_user() -> Combatant:
	return g.player_combatant

## Custom checks to see if a specific Card can be added to a specific Deck
## Overwrite as required
func can_add_to_deck(_deck:Deck) -> bool:
	return true

## Whether or not this card can currently be used by the Player
func can_use() -> bool:
	if g.player_combatant.luck < use_cost:
		return false
	return true
	
## Called to begin the use of this card
func start_use():
	Sound.play("use_card")
	use_started.emit(self)
	g.player_combatant.change_luck(-use_cost)
	if effect_name:
		g.battle_screen.make_effect(effect_name,
		g.battle_screen.get_effect_marker_pos(effect_marker_name))
	do_use()
signal use_started(card:Card)

## Actually do the effects associated with this card
## Overwrite as requried, make sure to call end_use or cancel_use at some point
func do_use():
	user.add_named_turn_phase("card_end_phase")
	
func end_use():
	use_ended.emit(self)
signal use_ended(card:Card)

func cancel_use():
	use_cancelled.emit(self)
signal use_cancelled(card:Card)

func _ready() -> void:
	icon_override = icon_override
	small_icon_override = small_icon_override
	suit_card_name = get_suit_card_name()

## Get the default icon for a card at the icons path
func get_default_icon(small:bool=false) -> Texture2D:
	var card_scene_path_name:String = scene_file_path
	var card_scene_file_name:String = card_scene_path_name.get_file()
	var card_scene_name:String = card_scene_file_name.get_basename()
	
	var icon_path:String
	if small:
		icon_path = "%s%s_small_icon.tres" % [CARD_ICON_BASE_PATH, card_scene_name]
	else:
		icon_path = "%s%s_icon.tres" % [CARD_ICON_BASE_PATH, card_scene_name]
	if not ResourceLoader.exists(icon_path):
		
		if small:
			icon_path = "%s%s_suit_small_icon.tres" % [CARD_ICON_BASE_PATH, suit]
		else:
			icon_path = "%s%s_suit_icon.tres" % [CARD_ICON_BASE_PATH, suit]
		
		if not ResourceLoader.exists(icon_path):
			Err.warn("No Card icon found with resource path %s, defaulting to fallback" % icon_path, 0)
			icon_path = "res://res/gfx/card/icons/fallback_icon.tres"
		
	var card_icon:Texture2D = load(icon_path)
	return card_icon

func _to_string() -> String:
	var s:String = "%s_%d[%s]" % [card_name, card_id, deck.deck_name if deck else "X"] 
	return s

	
static func create_from_name(card_name:String) -> Card:
	var card_path:String = "%s%s.tscn" % [CARD_BASE_PATH, card_name]
	if not ResourceLoader.exists(card_path):
		Err.err("No Card found with scene path %s" % card_path)
		
	var card_scene:PackedScene = load(card_path)
	
	var card:Card = card_scene.instantiate()
	return card
