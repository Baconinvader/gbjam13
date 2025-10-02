extends TurnPhase

class_name EffectPhase

var frames_name:String = ""

## Set this to get position from marker Node
var marker:String = ""
var pos:Vector2 = Vector2.ZERO

var parent:Node=null
var move_vec:Vector2 = Vector2(0,0)
var lifetime:float = -1.0

## If set, replaces timer time
var end_on_effect_end:bool = true


## The actual Effect created by this TurnPhase
var created_effect:Effect = null

func start(data:Dictionary[String,Variant]={}):
	super(data)
	if not frames_name:
		Err.warn("EffectPhase %s had empty \"frames_name\" property")
		return
	
	if marker and pos == Vector2.ZERO:
		pos = g.battle_screen.get_effect_marker_pos(marker)
	
	created_effect = g.battle_screen.make_effect(frames_name, pos, parent, move_vec, lifetime)
	if end_on_effect_end:
		created_effect.tree_exited.connect(_on_created_effect_tree_exited, CONNECT_ONE_SHOT)
	
func _on_created_effect_tree_exited():
	end({})
	
