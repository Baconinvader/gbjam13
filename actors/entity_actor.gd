extends Actor

class_name EntityActor

# The Entity associated with this EntityActor
var entity:Entity = null:set=_set_entity

func _set_entity(val:Entity):
	if val == entity:
		return
		
	if entity:
		if entity.actor and entity.actor != self:
			Err.warn("%s set Entity to %s from %s, but old Entity already had EntityActor %s" % [self, entity, val, entity.actor])
		else:
			entity.actor = null
	entity = val
	if entity:
		if entity.actor:
			Err.warn("%s set Entity to %s, but it already had EntityActor %s" % [self, entity, entity.actor])
		entity.actor = self

var creature:Creature:
	get: return entity as Creature if is_instance_valid(entity) else null



func _exit_tree() -> void:
	if entity:
		if entity.room and entity in entity.room.c_entities:
			entity.room.remove_actor(self)
		# Should clear entity.actor
		entity = null
		
