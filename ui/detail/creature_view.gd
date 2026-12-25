extends EntityView

class_name CreatureView

var creature:Creature:
	get: return entity as Creature if entity else null


func update_info():
	super()
	%health_bar.obj = entity
	
