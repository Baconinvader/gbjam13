extends TurnPhase

class_name CardEndPhase

func start(data:Dictionary[String,Variant]={}):
	super(data)
	card.use_ended.connect(_on_card_use_ended)
	card.end_use()
	
func _on_card_use_ended(_card:Card):
	end()
