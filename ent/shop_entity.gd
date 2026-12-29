extends Entity

class_name ShopEntity

## Used to set up the ShopEntity Deck
@export var cards_names_to_sell:Dictionary[String,int] = {}

#@onready var deck:Deck = %deck


@export var do_restore:bool = true


func interact():
	if not interaction_count:
		make_items()
	
	super()
		
	var restored:bool = false
	
	if not g.gs_flag("shop_interacted"):
		Dlg.queue_text(load("res://dlg/dlg_shop.dialogue"))
		restored = true
	
	if do_restore and not restored:
		if g.player_party_member.health < g.player_party_member.max_health:
			Dlg.restore_health()
			restored = true
		if g.player_party_member.luck < g.player_party_member.max_luck:
			Dlg.restore_luck()
			restored = true
		
	if not restored:
		var shop_screen:ShopScreen = g.main.start_screen(load("res://ui/screens/shop_screen.tscn"))
		#shop_screen.deck = %deck
		shop_screen.start()
		
		
func make_items():
	# Convert dict to array
	var card_names:Array[String] = []
	for card_name:String in cards_names_to_sell.keys():
		for i:int in cards_names_to_sell[card_name]:
			card_names.append(card_name)
		
	%deck.set_cards_from_names(card_names)
		
func load_data(dat:EntityData):
	super(dat)
	make_items()
	
func get_save_props() -> Array[String]:
	var props:Array[String] = super()
	props.append_array([
		"cards_names_to_sell"
	])
	return props
	
func update_animation():
	super()
	sprite_node.play("default")
