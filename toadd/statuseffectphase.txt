extends TurnPhase

class_name StatusEffectPhase

## Name of StatusEffect to apply to target, only used is status_effect_node not set
var status_effect:String
## Actual StatusEffect
var status_effect_node:StatusEffect

## Level of StatusEffect to apply to target
var level:int = 1

## Chance of succesfully applying StatusEffect
var chance:float = 1.0

func start(data:Dictionary[String,Variant]={}):
	super(data)
	if not status_effect and not status_effect_node:
		Err.err("No status effect name given for StatusEffectPhase %s" % self)
		end()
		return
	
	if not status_effect_node:
		status_effect_node = StatusEffect.from_data(status_effect, level)
	
	if not status_effect_node:
		Err.err("Unable to create StatusEffect for StatusEffectPhase %s" % self)
		end()
		return
		
	g.battle_screen.set_text("Tried to apply effect:\\n%s\\nto\\n%s" % [status_effect_node.pretty_name, target.combatant_name] )
		
func _on_waiting_for_confirmation_ended(_phase: TurnPhase) -> void:
	if confirmations == 1:
		var text:String
		if randf() <= chance:
			# Success!
			var res:bool = target.try_add_status_effect(status_effect_node)
			
			if res:
				text = "%s gains effect:\\n%s%s" % [target.combatant_name, status_effect_node.pretty_name, "\\n(%s)" % status_effect_node.description if status_effect_node.description else ""]
			else:
				text = "%s failed to gain effect:\\n%s" % [target.combatant_name, status_effect_node.pretty_name]
				
		else:
			text = "But it failed!"
		
		g.battle_screen.set_text(text)
		waiting_for_confirmation = true
	else:
		end()
