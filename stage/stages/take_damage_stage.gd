extends Stage

class_name TakeDamageStage

var targets:Array[Entity] = []
var target:Entity:
	get:
		return targets[0] if targets else null
	set(val):
		targets = [val]

var source:Entity = null
## Set this to override source text in get_text()
var source_name:String = ""

## If set, name of Effect used on EntityView
var effect_name:String = ""

## If set, name of sound to play
var damage_sound_name:String = ""

var amounts:Array[float] = []
var amount:float:
	get:
		return amounts[0] if amounts else null
	set(val):
		amounts = [val]

## If set, effect occurs in _on_started_late instead of _on_progressed and stage ends immediately
var instant:bool = false:set=_set_instant
func _set_instant(val:bool):
	instant = val
	if instant:
		finish_on_substage = 0
	else:
		finish_on_substage = 2

func get_text() -> String:
	var s:String = ""
	match substage:
		0:
			if instant:
				s = get_target_text()
		1:
			if not instant:
				s = get_target_text()
	
	return s

func get_target_text() -> String:
	var s:String = ""
	s = ""
	var i:int = 0
	for t:Entity in targets:
		s += "%s takes %d damage" % [t.pretty_name, amounts[i]]
		if source_name: s += " from %s" % source_name
		elif source: s += " from %s" % source.pretty_name
		s += "\\n"
		i += 1
	s = s.trim_suffix("\\n")
	return s

func _on_progressed(_stage: Stage) -> void:
	match substage:
		1:
			if not instant: # Technically redundant
				deal_damage()
			
func _on_started_late(_stage: Stage) -> void:
	if instant:
		deal_damage()
			
func deal_damage():
	if damage_sound_name:
		Sound.play(damage_sound_name)
	
	var i:int = 0
	for t:Entity in targets:
		t.take_damage(amounts[i], effect_name)
		i += 1

func should_cancel() -> bool:
	if super(): return true
	for t:Entity in targets:
		if not is_instance_valid(t): return true
		if is_zero_approx(t.health): return true	

	return false
