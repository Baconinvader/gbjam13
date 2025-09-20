extends Entity

class_name Pickup

enum PickupCategory {
	CARD = 1,
	ITEM = 2
}

@export var category:PickupCategory = PickupCategory.CARD

## If set, actual pickup created via this
@export var pickup_name:String = ""

## If set, overrides the texture taken from pickup_node
@export var static_sprite_override:Texture2D = null:set=_set_static_sprite_override
func _set_static_sprite_override(val:Texture2D):
	var old_val:Texture2D
	static_sprite_override = val
	if old_val != val: update_info()

## Actual thing that will be given to the player
var pickup:Node = null
var pickup_card:Card:
	get:return pickup as Card
var pickup_item:Item:
	get:return pickup as Item

func _ready() -> void:
	super()
	if not pickup:
		if pickup_name:
			pickup = create_pickup_from_name()
	update_info()
		
## Create and return actual Node from pickup_name
func create_pickup_from_name() -> Node:
	var pickup_node:Node = null
	match category:
		PickupCategory.CARD:
			pickup_node = Card.create_from_name(pickup_name)
		PickupCategory.ITEM:
			pickup_node = Item.from_data(pickup_name, 1)
	if not pickup_node:
		Err.err("Pickup %s failed to create pickup node from pickup_name: %s" % [self, pickup_name])
	return pickup_node
	
## Get the texture that represents the pickup, if any
func get_pickup_texture() -> Texture2D:
	if not pickup: return null
	match category:
		PickupCategory.CARD:
			return pickup_card.icon
		PickupCategory.ITEM:
			return pickup_item.tex
	return null

func check_can_interact() -> bool:
	if not super(): return false
	if not pickup: return false
	
	match category:
		PickupCategory.CARD:
			if not pickup_card.can_add_to_deck(g.player.total_deck):
				return false
		PickupCategory.ITEM:
			if not g.player.inventory.can_add_item(pickup_item):
				return false
	return true
	
func interact():
	super()
	Sound.play("pickup")
	match category:
		PickupCategory.CARD:
			Dlg.give_card(pickup_card)
		PickupCategory.ITEM:
			Dlg.give_item(pickup_item)
		
	destroy()
	
func update_info():
	if static_sprite_override:
		static_sprite_node.texture = static_sprite_override
	else:
		static_sprite_node.texture = get_pickup_texture()
