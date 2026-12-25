extends Order

class_name UseEquippedItemOrder

var item:Item

func get_pretty_name() -> String:
	return "Use %s" % item.name

func _on_executed(_order: Order) -> void:
	item.use(item.equipper, null)
