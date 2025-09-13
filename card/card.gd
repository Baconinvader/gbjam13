extends Node

class_name Card

const CARD_BASE_PATH:String = "res://card/"
const CARD_ICON_BASE_PATH:String = "res://res/gfx/card/icons/"
static var next_card_id:int = 0

@export var card_name:String = "Blank Card"

## If set, overrides the default icon taken from res/gfx/card/icons
@export var icon_override:Texture2D=null:set=_set_icon_override
func _set_icon_override(val:Texture2D):
	icon_override = val
	if icon_override:
		icon = icon_override
	else:
		icon = get_default_icon()
var icon:Texture2D

@export_multiline var description:String = "DESC"

@export var base_use_cost:int = 1


var use_cost:get=_get_use_cost
func _get_use_cost() -> int:
	return base_use_cost

## Unique ID for this specific Card instance
var card_id:int
func _init() -> void:
	card_id = next_card_id
	next_card_id += 1
	
## Deck currently managing this card, if any
var deck:Deck = null

## Custom checks to see if a specific Card can be added to a specific Deck
## Overwrite as required
func can_add_to_deck(deck:Deck) -> bool:
	return true

func _ready() -> void:
	icon_override = icon_override

## Get the default icon for a card at the icons path
func get_default_icon() -> Texture2D:
	var icon_path:String = "%s%s_icon.tres" % [CARD_ICON_BASE_PATH, card_name]
	if not ResourceLoader.exists(icon_path):
		Err.warn("No Card icon found with resource path %s, defaulting to fallback" % icon_path)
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
