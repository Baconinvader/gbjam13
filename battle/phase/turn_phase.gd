extends Node

class_name TurnPhase

const PHASE_BASE_PATH:String = "res://battle/phase/"

@export var phase_name_override:String = ""
var phase_name:String:get=_get_phase_name
func _get_phase_name() -> String:
	if phase_name_override:
		return phase_name_override
	else:
		var script:Script = get_script()
		var s:String = script.get_global_name()
		return s

@export var allow_card_select:bool = false:set=_set_allow_card_select
func _set_allow_card_select(val:bool):
	allow_card_select = val
	if is_started and not is_ended:
		g.battle_screen.drawn_card_list_node.allow_selection = allow_card_select

## Text to show when TurnPhase started
## For dynamic text override get_started_text()
@export_multiline var base_started_text:String = ""

## Text to show when TurnPhase ended
## For dynamic text override get_ended_text()
@export_multiline var base_ended_text:String = ""

## If set, start data for this Phase is sent with this Phase's data when ended
@export var pass_start_data:bool = true
## If set, call_deferred used for emitting start signal in start()
@export var defer_start_signal:bool = false

## If set > 0.0, end on timer
@export var phase_time:float = -1.0

## Combatant in charge of this Phase, set to default if not set
@export var combatant:Combatant = null
## "Target" of this Phase, set to default if not set
@export var target:Combatant = null
## Card responsible for this Phase, if any, set to default if not set
@export var card:Card = null

@export var has_target:bool = true
## If has_target set and target not set, target set to combatant instead of opponent
@export var target_self:bool = false

## Data to start this Phase with, updated with values passed to start()
@export var start_data:Dictionary[String,Variant] = {}
## May be put in start_data by Combatant
var prev_phase_data:Dictionary[String,Variant] = {}

@export_category("Effect")

## If this or effect_text set, an Effect will be created on phase start
@export var effect_frames_name:String = ""
@export var effect_text:String = ""

@export var effect_pos:Vector2 = Vector2.ZERO
@export var effect_lifetime:float = -1.0
@export var effect_colour:Color

#make_effect(frames_name:String, pos:Vector2, parent:Node=null, lifetime:float=-1.0)
#text

var is_started:bool = false
var is_ended:bool = false

@export_category("Confirmation")

## If set, wait for player to press A before continuing
@export var waiting_for_confirmation:bool = false:set=_set_waiting_for_confirmation
func _set_waiting_for_confirmation(val:bool):
	var old_val:bool = waiting_for_confirmation
	waiting_for_confirmation = val
	if old_val and not val:
		confirmations += 1
		waiting_for_confirmation_ended.emit(self)
		if end_on_first_confirmation:
			
			if not is_node_ready() or not is_started or is_ended:
				Err.warn("Attempted to end TurnPhase %s due to end_on_first_confirmation, but it's state was invalid" % self)
			else:
				end()
		
	elif not old_val and val:
		waiting_for_confirmation_started.emit(val)
		
## Incremented each time waiting_for_confirmation set, use to keep track of progress
var confirmations:int = 0
		
## If set, the first time waiting_for_confirmation is unset, this TurnPhase will end
@export var end_on_first_confirmation:bool=false
	
signal waiting_for_confirmation_started(phase:TurnPhase)
signal waiting_for_confirmation_ended(phase:TurnPhase)

## Start the phase, override as required
func start(data:Dictionary[String,Variant]={}):
	if is_started:
		Err.warn("Attempted to start TurnPhase %s, but it was already ended" % self)
		return
		
	
	is_started = true
	start_data.merge(data, true)
	for maybe_prop_name:String in start_data.keys():
		if maybe_prop_name in self:
			set(maybe_prop_name, start_data[maybe_prop_name])
			
	if not combatant:
		combatant = g.battle_manager.current
	if has_target and not target:
		if target_self:
			target = combatant
		else:
			var opposition = g.battle_manager.combatants_dict.get(
				"Enemy" if combatant.side == "Player" else "Player", [])
			if opposition:
				target = opposition[0]
			else:
				Err.warn("TurnPhase %s tried to select empty opposition")
	
	if combatant.side == "Player":
		card = g.battle_screen.turn_card
	combatant.current_phase = self
			
	print("starting phase ",self)
		
			
	if phase_time >= 0.0:
		if is_zero_approx(phase_time):
			_on_timer_timeout.call_deferred()
		else:
			%timer.wait_time = phase_time
			%timer.start()
		
	if defer_start_signal:
		started.emit.call_deferred(self, start_data)
	else:
		started.emit(self, start_data)
signal started(phase:TurnPhase, start_data:Dictionary[String,Variant])
	
## End this Phase and pass data to the new Phase.
## Override or add to pass_data as required
func end(pass_data:Dictionary[String,Variant]={}):
	if is_ended:
		Err.warn("Attempted to end TurnPhase %s, but it was already ended" % self)
		return
		
	print("ending phase ",self)
		
	is_ended = true
	# Copy over start data
	if pass_start_data:
		pass_data["start_data"] = start_data
	ended.emit(self, pass_data)
	queue_free()
signal ended(phase:TurnPhase, pass_data:Dictionary[String,Variant])

## Override as required
func get_started_text() -> String:
	return base_started_text
	
## Override as required
func get_ended_text() -> String:
	return base_ended_text

func _on_timer_timeout() -> void:
	end({})
	
func _input(ev: InputEvent) -> void:
	if not is_started or is_ended or g.battle_screen.more_text_to_show:
		return
	_started_input(ev)
	
## Like _input, but only calls if this is the current phase
func _started_input(ev: InputEvent) -> void:
	if waiting_for_confirmation:
		if ev.is_action_pressed("a"):
			var bb = g.battle_screen.text_box.dialogue_line
			waiting_for_confirmation = false
	
func _to_string() -> String:
	if not is_instance_valid(self):
		return "-INV-"
	var s:String = "%s(%s->%s)_[%d,%d]" % [phase_name,
	combatant.combatant_name if combatant else "X",
	target.combatant_name if target else "X",
	int(is_started), int(is_ended)]
	
	return s
	
static func create_from_name(phase_name:String, dat:Dictionary[String,Variant]) -> TurnPhase:
	var phase_path:String = "%s%s.tscn" % [PHASE_BASE_PATH, phase_name]
	if not ResourceLoader.exists(phase_path):
		Err.err("No Phase found with scene path %s" % phase_path)
		
	var phase_scene:PackedScene = load(phase_path)
	
	var phase:TurnPhase = phase_scene.instantiate()
	phase.start_data = dat
	return phase
