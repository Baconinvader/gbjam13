extends Entity

class_name Pickup

enum PickupCategory {
	CARD = 1,
	ITEM = 2,
	MONEY = 3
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
var pickup_amount:int:
	get:return int(pickup_name)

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
		PickupCategory.MONEY:
			pickup_node = null
	if not pickup_node and category != PickupCategory.MONEY:
		Err.err("Pickup %s failed to create pickup node from pickup_name: %s" % [self, pickup_name])
	return pickup_node
	
## Get the texture that represents the pickup, if any
func get_pickup_texture() -> Texture2D:
	if not pickup and category != PickupCategory.MONEY:
		return null
	
	match category:
		PickupCategory.CARD:
			return pickup_card.icon
		PickupCategory.ITEM:
			return pickup_item.tex
		PickupCategory.MONEY:
			return preload("res://res/gfx/items/coin.tres")
	return null

func check_can_interact() -> bool:
	if not super(): return false
	if not pickup and category != PickupCategory.MONEY: return false
	
	match category:
		PickupCategory.CARD:
			if not pickup_card.can_add_to_deck(g.player.total_deck):
				return false
		PickupCategory.ITEM:
			if not g.player.inventory.can_add_item(pickup_item):
				return false
		PickupCategory.MONEY:
			return true
	return true
	
func interact():
	super()
	
	match category:
		PickupCategory.CARD:
			Dlg.give_card(pickup_card)
			Sound.play("pickup_alt")
		PickupCategory.ITEM:
			Dlg.give_item(pickup_item)
			Sound.play("pickup")
		PickupCategory.MONEY:
			Dlg.give_money(pickup_amount)
			Sound.play("pickup")
	destroy()
	
func update_info():
	if not is_node_ready():
		return
		
	if sprite_node and sprite_node.sprite_frames:
		if static_sprite_node:
			static_sprite_node.visible = false
	else:
		if static_sprite_node:
			static_sprite_node.visible = true
			if static_sprite_override:
				static_sprite_node.texture = static_sprite_override
			else:
				static_sprite_node.texture = get_pickup_texture()
