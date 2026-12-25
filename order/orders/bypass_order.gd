extends Order

class_name BypassOrder

var blocker:Blocker

var bypasser:Node

func get_pretty_name() -> String:
	var s:String = "%s%s" % [blocker.get_bypass_order_text(), blocker.get_using_suffix(bypasser)]
	return s

func _on_executed(_order: Order) -> void:
	Stage.qs(null, "bypass", {"blocker":blocker, "bypasser":bypasser}, true)
	#blocker.bypass()
