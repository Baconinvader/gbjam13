extends Entity

class_name ShopEntity

## Used to set up the ShopEntity Deck
@export var cards_names_to_sell:Dictionary[String,int] = {}

@onready var deck:Deck = %deck

func interact():
	if not interaction_count:
		# Convert dict to array
		var card_names:Array[String] = []
		for card_name:String in cards_names_to_sell.keys():
			for i:int in cards_names_to_sell[card_name]:
				card_names.append(card_name)
			
		%deck.set_cards_from_names(card_names)
		
	super()
	var shop_screen:ShopScreen = Screen.create_from_name("shop_screen")
	shop_screen.deck = %deck
	shop_screen.start()
