extends TurnPhase

class_name CardAttackPhase

var damage:float = 1.0

func start(data:Dictionary[String,Variant]={}):
	super(data)
	g.battle_screen.make_effect("damage_effect", g.battle_screen.get_effect_marker_pos("enemy"))
	Sound.play("attack")

func _on_ended(_phase: TurnPhase, _pass_data: Dictionary[String, Variant]) -> void:
	combatant.add_named_turn_phase("damage_phase", {"damage":damage})
