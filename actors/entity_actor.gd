extends Actor

class_name EntityActor

# The Entity associated with this EntityActor
var entity:Entity = null

var creature:Creature:
	get: return entity as Creature if is_instance_valid(entity) else null
