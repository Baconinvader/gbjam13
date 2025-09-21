extends Bar

class_name MoneyBar

func _ready() -> void:
	super()
	text = "%s: " % g.CUR
	
