extends Node

class_name Stage

const BASE_STAGE_PATH:String = "res://stage/stages/"

## Set when created, for debugging
var init_stacktrace:String = ""

## TODO implement
## Time this Stage would take
var time:int = 0


## Unique stage id
var stage_id:int
static var next_stage_id:int = 1
var has_been_renamed:bool = false

func _init() -> void:
	stage_id = next_stage_id
	next_stage_id += 1
	
	# Set debug stacktrace
	var s:String = ""
	for line in get_stack():
		var ls:String = "%s:%s (%s)\n" % [line["function"], line["line"], line["source"]]
		s += ls
	s.trim_suffix("\n")
	init_stacktrace = s
	
	if not has_been_renamed:
		pass
		
func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE:
		#var s1 = get_script().get_global_name()
		#var s2 = scene_file_path.get_file().trim_suffix(".tscn")
		#var s3 = get_script().get_instance_base_type()
		#pass
		root_name = get_script().get_global_name()
		name = "%s_%d" % [root_name, stage_id]
	if what == NOTIFICATION_PATH_RENAMED:
		has_been_renamed = true

		
var root_name:String = "---"
## Name of Stage
@export var stage_name:String:get=_get_stage_name,set=_set_stage_name
func _get_stage_name() -> String:
	if _stage_name_override and _stage_name_override != "---":
		return _stage_name_override
	#var file_name:String = root_name#get_script().get_global_name() #scene_file_path.get_file().trim_suffix(".tscn")
	#var o_name:String = file_name.capitalize()
	return root_name# o_name
	
var _stage_name_override:String = ""
func _set_stage_name(val:String):
	_stage_name_override = val

## Used to determine what order to process stages in (higher is sooner)
@export var priority:float = 0.0

var is_started:bool = false
var is_finished:bool = false

var is_cancelled:bool = false

## Prefer this to overriding start()
signal started(stage:Stage)

## Emitted before started, used for ordering
signal started_early(stage:Stage)
## Emitted after started, used for ordering
signal started_late(stage:Stage)


## If set, finish() will be called as soon as progress() finished
var finish_queued:bool = false
## Prefer this to overriding finish()
signal finished(stage:Stage)

signal cancelled(stage:Stage)

## Incremented whenever progressed
var substage:int = 0

## Children of this Stage, will execute when start_child_stage() called
## Modify through add_child_stage
var children:Array[Stage] = []

## Currently executing child Stage, if any.
## Set via start_child_stage
var current_child:Stage = null:set=_current_child_set
func _current_child_set(val:Stage):
	if current_child:
		current_child.started.disconnect(_on_current_child_started)
		current_child.finished.disconnect(_on_current_child_finished)
		current_child.progressed.disconnect(_on_current_child_progressed)
		
		# Both should emit nested_child_x
		current_child.child_started.disconnect(_on_current_child_child_started)
		current_child.child_finished.disconnect(_on_current_child_child_finished)
		current_child.child_progressed.disconnect(_on_current_child_child_progressed)
		
		current_child.nested_child_started.disconnect(_on_current_child_nested_child_started)
		current_child.nested_child_finished.disconnect(_on_current_child_nested_child_finished)
		current_child.nested_child_progressed.disconnect(_on_current_child_nested_child_progressed)
		
	current_child = val
	if current_child:
		current_child.started.connect(_on_current_child_started)
		current_child.finished.connect(_on_current_child_finished)
		current_child.progressed.connect(_on_current_child_progressed)
		
		# Both should emit nested_child_x
		current_child.child_started.connect(_on_current_child_child_started)
		current_child.child_finished.connect(_on_current_child_child_finished)
		current_child.child_progressed.connect(_on_current_child_child_progressed)
		
		current_child.nested_child_started.connect(_on_current_child_nested_child_started)
		current_child.nested_child_finished.connect(_on_current_child_nested_child_finished)
		current_child.nested_child_progressed.connect(_on_current_child_nested_child_progressed)
	



## Like a nested version of current_child
var current_executing_child:Stage:get=_get_current_executing_child
func _get_current_executing_child() -> Stage:
	var c:Stage = current_child
	while c and c.current_child:
		c = c.current_child
	return c

## Stages to execute after current_child is finished
## Modify through queue_child_stage
var child_queue:Array[Stage] = []

## Parent Stage of this Stage, if any
var parent:Stage = null

## Object that is responsible for creating this Stage, if any
var obj:Node = null
var actor:Actor:
	get: return obj as Actor if is_instance_valid(obj) else null
var entity:Entity:
	get: return obj.entity as Entity if (is_instance_valid(obj) and obj is EntityActor) else null
var creature:Creature:
	get: return obj.creature as Creature if (is_instance_valid(obj) and obj is EntityActor) else null
var room:Room:
	get: return obj as Room if is_instance_valid(obj) else null

## Emitted when child started
signal child_started(stage:Stage)
## Emitted when child finished
signal child_finished(stage:Stage)
## Emitted when child progressed
signal child_progressed(stage:Stage)


## Emitted when nested child started
signal nested_child_started(stage:Stage)
## Emitted when nested child finished
signal nested_child_finished(stage:Stage)
## Emitted when nested child progressed
signal nested_child_progressed(stage:Stage)

## Optional, used for convinience
@export var substage_names:Array[String] = ["", "", "", "", ""]
var substage_name:String:
	get():
		return substage_names[substage] if substage < substage_names.size() else ""

## If set, Stage will finish automatically when substage_name is blank
@export var finish_on_no_substage_name:bool = false
## If set, Stage will finish automatically when get_text() is blank
@export var finish_on_no_text:bool = false
## If set, finish_on_no_text will not apply if substage == 0
@export var finish_on_no_text_ignore_start:bool = true

## If set != -1, Stage will finish automatically when substage reaches a certain value
@export var finish_on_substage:int = -1

## If set, get_res() used instead of get_text()
@export var use_dialogue_res:bool = false

## Prefer this to overriding progress
signal progressed(stage:Stage)


func start():
	print("START stage %s" % self)
	if is_started:
		Err.warn("Attempted to start %s, but it was already started" % self)
		return
	is_started = true
	
	# Problem is order of signal connections
	# we start the base stage
	# -> Stage._on_started connection gives child stage
	# -> -> which then starts itself
	# -> StageManager._on_current_base_stage_started connection emits stage_started
	# -> -> MainTextBox._on_stage_manager_stage_started connection sets tb stage to base stage
	# -> Stage.start() in base stage (signal emitter function) then also ends immediately via should_end() -> end()
	# -> -> (should check for child stage)
	# (Changed MainTextBox._on_stage_manager_stage_started to use g.current_stage but this will need to be changed back)
	
	started_early.emit(self)
	started.emit(self)
	started_late.emit(self)
	
	# Check end requirements
	if not child_queue and not current_child and should_end():
		end()
		

func end():
	print("END stage %s" % self)
	if is_finished:
		Err.warn("Attempted to finish %s, but it was already finished" % self)
		return
	is_finished = true
	
	# Hold off on finished signal until we are sure no other children are queued
	# Otherwise pre-emptive ending of parent could occur
	var do_end_parent:bool = false
	if parent:
		if not parent.child_queue:
			if parent.current_child != self:
				Err.warn("Parent of %s has unexpected current_child %s" % [self, parent.current_child])
			if parent.should_end(1):
				do_end_parent = true
				
				
	finished.emit(self)
	
	# In case freeing occurs?
	if do_end_parent:
		print(self, " ends parent ",parent)
		parent.end()
	queue_free()
	
## Stop this Stage and all child stages
func cancel():
	print("CANCEL stage %s" % self)
	is_finished = true
	is_cancelled = true
	finished.emit(self)
	cancelled.emit(self)
	queue_free()
	g.stage_manager.stage_list.erase(self)
	for child:Stage in children.duplicate():
		child.cancel()
		

	
func progress():
	
	if not is_started:
		Err.err("Attempted to progress %s before it started" % self)
		return
		
	substage += 1
	print("PROGRESS stage %s" % self)
	
	# Check end requirements
	if should_end():
		end()
		
	if not is_finished:
		progressed.emit(self)
		
## Whether or not this Stage should end the text time it progresses
func should_end(inc_substage:int=0) -> bool:
	if finish_on_no_substage_name and substage_name == "":
		return true
	elif finish_on_no_text and (not finish_on_no_text_ignore_start or substage+inc_substage > 0) and ((not use_dialogue_res and get_text() == "") or (use_dialogue_res and not get_res())):
		return true
	elif finish_on_substage != -1 and substage+inc_substage >= finish_on_substage:
		if substage+inc_substage > finish_on_substage:
			Err.warn("should_end checked subtage (%d+%d) > finish_on_substage val %d for %s" % [substage, inc_substage, finish_on_substage, self])
		return true
	elif finish_queued:
		return true
	return false
	
## Whether or not this Stage is invalid (e.g. target death) and should be cancelled
func should_cancel() -> bool:
	return false

#region Children
	
## Add a new child Stage
func add_child_stage(child_stage:Stage):
	if child_stage.owner:
		Err.warn("%s tried to add new child %s, but it has owner %s" % [self, child_stage, child_stage.owner])
		child_stage.owner.remove_child(child_stage)
		
	%children.add_child(child_stage)
	child_stage.parent = self
	
	if not child_stage.obj:
		child_stage.obj = obj
		
	children.append(child_stage)
	
## Add a new child Stage and either queue or start it
func queue_child_stage(child_stage:Stage):
	add_child_stage(child_stage)
	if child_queue or current_child:
		child_queue.append(child_stage)
	else:
		start_child_stage(child_stage)
	
## Start a child Stage, dequeing if needed
func start_child_stage(stage:Stage):
	print("%s starting child %s" % [self, stage])
	if current_child:
		Err.warn("%s attempted to start child %s, but has existing current_child %s" % [self, stage, current_child])
		return
		
	if stage.is_started:
		Err.warn("%s tried to start child %s, but it was already started" % [self, stage])
		return
		
	if stage in child_queue:
		child_queue.erase(stage)
		
	if stage in children:
		children.erase(stage)
	else:
		Err.warn("%s tried to start child %s, but it was not in children list" % [self, stage])
		
	current_child = stage
	
	
	current_child.start()
	#print("prog def call from ",self)
	#g.stage_manager.progress.call_deferred()
	#progress.call_deferred()
	
## Find and start a child stage either by name or stage_name
func start_named_child_stage(stage_name:String):
	for child:Node in %children.get_children():
		var child_stage := child as Stage
		if not child_stage:
			continue
			
		if child_stage.name == stage_name or child_stage.stage_name == stage_name:
			start_child_stage(child_stage)
			return
	
func _on_current_child_started(stage:Stage):
	if stage != current_child:
		Err.err("Unexpected current child start %s != %s" % [stage, current_child])
		return
	child_started.emit(stage)
	nested_child_started.emit(stage)
	
	
func _on_current_child_finished(stage:Stage):
	if stage != current_child:
		Err.err("Unexpected current child finish %s != %s" % [stage, current_child])
		return
		
	current_child = null
	child_finished.emit(stage)
	nested_child_finished.emit(stage)
		
	# Start next if needed
	if child_queue:
		start_child_stage(child_queue[0])
	
	
func _on_current_child_progressed(stage:Stage):
	if stage != current_child:
		Err.err("Unexpected current child progress %s != %s" % [stage, current_child])
		return
	child_progressed.emit(stage)
	nested_child_progressed.emit(stage)
	
	
func _on_current_child_child_started(stage:Stage):
	nested_child_started.emit(stage)
func _on_current_child_child_finished(stage:Stage):
	nested_child_finished.emit(stage)
func _on_current_child_child_progressed(stage:Stage):
	nested_child_progressed.emit(stage)

func _on_current_child_nested_child_started(stage:Stage):
	nested_child_started.emit(stage)
func _on_current_child_nested_child_finished(stage:Stage):
	nested_child_finished.emit(stage)
func _on_current_child_nested_child_progressed(stage:Stage):
	nested_child_progressed.emit(stage)
	
#endregion


## Get text to display based on context and substage.
## Override as required
func get_text() -> String:
	return "%s: %s(%d)" % [self, substage_name, substage]
	
## In case we want to use .dlg instead of pure text
func get_res() -> DialogueResource:
	return null

## Make a new Stage as a child of this Stage
func mcs(child_stage_name:String, kwargs:Dictionary[String,Variant]={}) -> Stage:
	var new_stage:Stage = ms(child_stage_name, kwargs)
	print("%s made child stage %s" % [self, child_stage_name])
	queue_child_stage(new_stage)
	return new_stage

## Make a new Stage
static func ms(new_stage_name:String, kwargs:Dictionary[String,Variant]={}) -> Stage:
	# Attempt to make via scene
	var scene_path:String = g.scene_path_from_name(new_stage_name, g.NameType.STAGE)
	
	
	var new_stage:Stage = null
	if not ResourceLoader.exists(scene_path):
		scene_path = g.scene_path_from_name(new_stage_name+"_stage", g.NameType.STAGE)
	if not ResourceLoader.exists(scene_path):
		scene_path = g.scene_path_from_name(new_stage_name.to_snake_case(), g.NameType.STAGE)
	if not ResourceLoader.exists(scene_path):
		scene_path = g.scene_path_from_name(new_stage_name.to_snake_case()+"_stage", g.NameType.STAGE)
	
	print(scene_path)
	new_stage = load(scene_path).instantiate()
	#new_stage.stage_name = new_stage_name
		
	for k:String in kwargs:
		var v = kwargs[k]
		new_stage.set(k,v)
		
	return new_stage
	
## Queue a new Stage to be added when new stages added in StageManager
static func qs(obj:Object, new_stage_name:String, kwargs:Dictionary[String,Variant]={}, execute_immediately:bool=false) -> Stage:
	var new_stage:Stage = ms(new_stage_name, kwargs)
	new_stage.obj = obj
	g.stage_manager.queued_new_stages.append(new_stage)
	
	if execute_immediately:
		g.stage_manager.add_new_stages()
		
	return new_stage
	
## Queue a new Stage or make it a child of an existing Stage
static func qcs(p:Stage, obj:Object, new_stage_name:String, kwargs:Dictionary[String,Variant]={}, execute_immediately:bool=false) -> Stage:
	var new_stage:Stage
	if p:
		new_stage = p.mcs(new_stage_name, kwargs)
	else:
		new_stage = qs(obj, new_stage_name, kwargs, execute_immediately)
	return new_stage
	
## Queue a new Stage or make it a child of the current Stage
static func qccs(obj:Object, new_stage_name:String, kwargs:Dictionary[String,Variant]={}) -> Stage:
	return qcs(g.stage_manager.current_stage, obj, new_stage_name, kwargs, true)
	
static func mos(order_name_list:Array[String]) -> OrderStage:
	var new_stage:OrderStage = g.node_from_name("order_stage", g.NameType.STAGE) as Stage
	new_stage.order_names = order_name_list
	return new_stage
	
func _to_string() -> String:
	if not is_instance_valid(self):
		return "-INV-"
	var s:String = "Sge:%s(%s/%s/%s/%d)" % [name, obj, "1" if is_started else "0", "1" if is_finished else "0", substage]
	if parent:
		s += "<- %s_%d" % [parent.stage_name, parent.stage_id]#.trim_prefix("Stage: ")
	return s
