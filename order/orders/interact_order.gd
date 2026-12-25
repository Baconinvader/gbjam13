extends Order

class_name InteractOrder

var interactable:Entity

func get_pretty_name() -> String:
	return "%s" % interactable.get_order_text()

func _on_executed(_order: Order) -> void:
	interactable.interact()
