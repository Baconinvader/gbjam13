extends ActorsScreen

class_name BattleScreen

@onready var battle_handler:BattleHandler = %battle_handler

## Set true after initial Combatant (views) set
var combatants_setup:bool = false

func add_actor(actor:Actor) -> Array[ActorView]:
	var actor_view:ActorView 
	var new_views:Array[ActorView] = []
	if actor is PartyMember:
		actor_view = load("res://ui/battle/battle_party_member_view.tscn").instantiate()
		actor_view.actor = actor
		add_actor_view(actor_view)
		new_views.append(actor_view)
		
	elif actor is EnemyCombatant:
		actor_view = load("res://ui/battle/enemy_actor_view.tscn").instantiate()
		actor_view.actor = actor
		add_actor_view(actor_view)
		new_views.append(actor_view)
		
	else:
		return super(actor)
		
	return new_views

func place_actor_view(actor_view:ActorView):
	var cav := actor_view as CombatantActorView
	if cav:
		if actor_view.actor is EnemyCombatant:
			%enemy_views_list.place_view(cav)
		elif actor_view.actor is PartyMember:
			%party_member_views_list.place_view(cav)
		else:
			super(actor_view)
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
	combatants_setup = true


func _on_battle_handler_current_set() -> void:
	update_details()


func _on_battle_handler_combatant_added(combatant: Combatant) -> void:
	if not combatant in actors:
		actors.append(combatant)
		update_info()
