extends ActorView

class_name CreatureActorView

func _set_actor(val:Actor):
	if actor == val: return
	
	if actor:
		actor.damage_taken.disconnect(_on_actor_damage_taken)
		actor.healed.disconnect(_on_actor_damage_taken)
		
	super(val)
	if actor:
		actor.damage_taken.connect(_on_actor_damage_taken)
		actor.healed.connect(_on_actor_damage_taken)
		
	update_info()
	
func _on_actor_damage_taken(amount:float, effect_name:String):
	if effect_name:
		var new_effect:Effect = Effect.make_effect(effect_name, size*0.5, self, Vector2.ZERO, -1.0)
		new_effect.scale = size / new_effect.frames_size
		
func _on_actor_healed(amount:float, effect_name:String):
	if effect_name:
		var new_effect:Effect = Effect.make_effect(effect_name, size*0.5, self, Vector2.ZERO, -1.0)
		new_effect.scale = size / new_effect.size

var creature:Creature:
	get: return actor.entity as Creature if actor is EntityActor else null


func update_info():
	super()
	%health_bar.obj = creature
	
