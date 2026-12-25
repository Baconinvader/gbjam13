extends Stage

class_name OrderStage

@export var order_names:Array[String] = [
	"","","",
	"","","",
	"","",""
]

func get_text() -> String:
	return "---"
	
func _on_started(_stage: Stage) -> void:
	g.order_manager.set_order_names(order_names)
