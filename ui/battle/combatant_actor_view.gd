extends ActorView

class_name CombatantActorView

## Typed version of actor
var combatant:Combatant:
	get:
		return actor as Combatant if actor is Combatant else null

@export var show_name:bool = true:
	set(val):
		show_name = val
		if is_node_ready(): update_info()
@export var show_health_bar:bool = true:
	set(val):
		show_health_bar= val
		if is_node_ready(): update_info()

func update_info():
	if not actor:
		%name.visible = false
		%health_bar.visible = false
		return
		
	%name.visible = show_name
	%health_bar.visible = show_health_bar

	if show_name: %name.text = actor.actor_name
	if show_health_bar: %health_bar.obj = actor
	
