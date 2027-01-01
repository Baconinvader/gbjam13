extends ActorView

class_name PlayerHUDView

func _set_actor(val:Actor):
	if actor == val: return
	super(val)
	%health_bar.obj = val
