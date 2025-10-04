extends TurnPhase

class_name AttackPhase

var damage:float = 1.0

func get_started_text() -> String:
	var s:String = "%s attacks %s!" % [combatant.combatant_name, target.combatant_name]
	return s

func start(data:Dictionary[String,Variant]={}):
	super(data)
	g.battle_screen.make_effect("damage_effect", g.battle_screen.get_combatant_effect_pos(target))
	Sound.play("attack")

func _on_ended(_phase: TurnPhase, _pass_data: Dictionary[String, Variant]) -> void:
	combatant.add_named_turn_phase("damage_phase", {"damage":damage})
