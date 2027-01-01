extends ActorsScreen

class_name BattleScreen

@onready var battle_handler:BattleHandler = %battle_handler

func place_actor_view(actor_view:ActorView):
	if actor_view is EnemyActorView:
		%enemy_views_list.place_view(actor_view)
	else:
		super(actor_view)

func update_details(det_string:String = "\n"):
	for combatant:Combatant in battle_handler.combatants:
		det_string += "%s\n" % [combatant.actor_name]
	super(det_string)

## Add Combatants to BattleHandler, and actors list if not in it already
func setup_combatants(combatants_list:Array[Combatant]):
	var existing_actors:Array[Actor] = actors
	var actors_changed:bool = false
	for combatant:Combatant in combatants_list:
		if not combatant in actors:
			existing_actors.append(combatant)
			actors_changed = true
		battle_handler.add_combatant(combatant)
		
	if actors_changed:
		actors = existing_actors
		
	battle_handler.start()


func _on_battle_handler_current_set() -> void:
	update_details()


func _on_battle_handler_combatant_added(combatant: Combatant) -> void:
	%enemy_views_list.add_view(combatant)
