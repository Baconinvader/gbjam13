extends TurnPhase

class_name TextPhase

var lines:Array = []
var index:int = 0

func start(data:Dictionary[String,Variant]={}):

	super(data)
	

func get_started_text() -> String:
	return lines[0]
	

func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if confirmations >= lines.size():
		end()
	else:
		index = confirmations-1
		g.battle_screen.set_text(lines[index])
		waiting_for_confirmation = true
