extends TurnPhase

class_name LuckRestorePhase

## Luck to restore
var restore_amount:float = 2.0

## Amount that was actually restored
var real_restore_amount:float = 0.0

func get_started_text() -> String:
	var s:String = "%s restores their luck..." % target.combatant_name
	return s
	
func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if confirmations == 1:
		g.battle_screen.make_effect("heal_effect", g.battle_screen.get_combatant_effect_pos(target))
		combatant.add_named_turn_phase("luck_change_phase", {"amount":restore_amount})
		end()
