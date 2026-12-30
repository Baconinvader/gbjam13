extends Node

class_name StageManager

## Used for timing management,
## this is not real time but in-game time units
var time:int = 0

## Time since get_stages last called
var last_stage_time:int = time

## Current Stage (not including child stages)
var current_base_stage:Stage = null:set=_set_current_base_stage
func _set_current_base_stage(val:Stage):
	if current_base_stage:
		current_base_stage.started.disconnect(_on_current_base_stage_started)
		current_base_stage.finished.disconnect(_on_current_base_stage_finished)
		current_base_stage.progressed.disconnect(_on_current_base_stage_progressed)
		
		current_base_stage.nested_child_started.disconnect(_on_current_base_stage_nested_child_started)
		current_base_stage.nested_child_finished.disconnect(_on_current_base_stage_nested_child_finished)
		current_base_stage.nested_child_progressed.disconnect(_on_current_base_stage_nested_child_progressed)
		
	current_base_stage = val
	if current_base_stage:
		current_base_stage.started.connect(_on_current_base_stage_started)
		current_base_stage.finished.connect(_on_current_base_stage_finished)
		current_base_stage.progressed.connect(_on_current_base_stage_progressed)
		
		current_base_stage.nested_child_started.connect(_on_current_base_stage_nested_child_started)
		current_base_stage.nested_child_finished.connect(_on_current_base_stage_nested_child_finished)
		current_base_stage.nested_child_progressed.connect(_on_current_base_stage_nested_child_progressed)



## Current Stage, including current executing child Stage(s)
var current_stage:Stage:get=_get_current_stage
func _get_current_stage() -> Stage:
	var c:Stage = current_base_stage
	if not c: return null
	while c.current_child:
		c = c.current_child
	return c

## All the Stages queued to execute, 
## but not really a queue as can go out-of-order theoretically
var stage_list:Array[Stage] = []

## Emitted whenever add_new_stages called
signal stages_set()

## Emitted whenever a new (nested) Stage started
signal stage_started(stage:Stage)

## Emitted whenever a (nested) Stage ended
signal stage_finished(stage:Stage)

## Emitted whenever a (nested) Stage progressed
signal stage_progressed(stage:Stage)

## Emitted whenever the text from a (nested) Stage progressing has finished being shiown
signal stage_revealed(stage:Stage)

## If non-empty when get_new_stages() called, these are used as the new stages
var queued_new_stages:Array[Stage] = []

## Get all the stages Entities want to do
func get_new_stages() -> Array[Stage]:
	var diff:float = time - last_stage_time
	last_stage_time = time
	
	var stages:Array[Stage] = []
	
	if queued_new_stages:
		stages = []
		
		# TODO look into this
		queued_new_stages.duplicate()
		for stage:Stage in queued_new_stages:
			if not is_instance_valid(stage): continue
			stages.append(stage)
		
		queued_new_stages.clear()
	else:
		if g.level:
			stages += g.level.get_stages()
			
		if g.current_screen is ActorsScreen:
			stages += g.current_screen.get_stages()
		
	return stages
	
## Pick the next Stage to execute
func pick_stage(stages:Array[Stage]) -> Stage:
	# TODO improve
	
	var priority_stage:Stage = null
	for stage:Stage in stages:
		#if not is_instance_valid(stage) or stage.is_queued_for_deletion():
		#	continue
			
		if not priority_stage or stage.priority > priority_stage.priority:
			priority_stage = stage
	
	return priority_stage
	
## Remove all stages from the stage_list that are no longer valid
func cancel_invalid_stages():
	var stages_to_cancel:Array[Stage] = []
	for stage:Stage in stage_list:
		#if is_instance_valid(stage) and not stage.is_queued_for_deletion():
		if stage.should_cancel():
			stages_to_cancel.append(stage)
			
	for stage:Stage in stages_to_cancel:
		stage.cancel()
	
## Pick a Stage from the Stage list to be the current_base_stage, if there are any
func set_current_from_stage_list():
	if not stage_list:
		current_base_stage = null
		return
		
	current_base_stage = pick_stage(stage_list)
	stage_list.erase(current_base_stage)
	
	current_base_stage.start()
		
	
## Refresh stage_list
func add_new_stages():
	if current_stage:
		Err.warn("Attempted to add new stages, but StageManager had current %s (base %s), list:%s" % [current_stage, current_base_stage, stage_list])
	stage_list.clear()
	
	current_base_stage = null
	
	var new_stages:Array[Stage] = get_new_stages()
	for new_stage:Stage in new_stages:
		add_new_stage(new_stage)
	print("added stages:",new_stages)
	
	# Repeated set_current_from_stage_list calls in case Stage instantly ends
	var stage_ended:bool = true
	while stage_ended:
		print("setting current in add_new_stages()")
		set_current_from_stage_list()
		if current_stage:
			stage_ended = current_stage.is_finished
		else:
			stage_ended = false
	stages_set.emit()
	
## Add a new base stage to the stage list
func add_new_stage(stage:Stage):
	if stage in stage_list:
		Err.err("%s tried to add new stage %s, but it was already in stage list" % [self, stage])
	
	if stage.owner:
		Err.warn("%s tried to add new stage %s, but it has owner %s" % [self, stage, stage.owner])
		stage.owner.remove_child(stage)
		
	%stages.add_child(stage)
	stage_list.append(stage)
	
## Go through the current stage
func progress():
	Err.warn("PROGRESSING %s (%s)" % [current_stage, current_base_stage], 3)
	var get_new_stage:bool = true
	
	
	while get_new_stage:
		get_new_stage = false
		
		var c_stage:Stage = current_stage
		if not c_stage or c_stage.is_finished or c_stage.is_cancelled:
			print("getting new stage as c_stage %s invalid" % c_stage)
			get_new_stage = true
		
		else:
			
			if c_stage.should_cancel():
				print("getting new stage as cancelling ",c_stage)
				c_stage.cancel()
				get_new_stage = true
				continue
			
		
		if not get_new_stage:
			current_stage.progress()
			print("current stage set ",c_stage," -> ",current_stage)
			if current_stage.is_finished:
				print("getting new stage as current stage %s is_finished == true after starting" % current_stage)
				get_new_stage = true
			

		
		if get_new_stage:
			cancel_invalid_stages()
			if stage_list:
				set_current_from_stage_list()
			elif queued_new_stages:
				add_new_stages()
			else:
				# There are no queued stages to execute 
				g.order_manager.add_new_base_orders()
				
				# If no Orders have been added, then go through stages again
				# occurs for e.g. combat
				if not g.order_manager.orders:
					add_new_stages()
				else:
					get_new_stage = false
		
## Call this through a text box or something else, not called internally
func finish_reveal():
	stage_revealed.emit(current_stage)
		
func _on_current_base_stage_started(stage:Stage):
	print("starting base %s" % stage)
	stage_started.emit(stage)
	
	#print("prog def call")
	# Don't call in nested_child_stage started as it is called for each nest layer
	# call_deferred within Stage instead
	#progress.call_deferred()
	#progress()
func _on_current_base_stage_finished(stage:Stage):
	print("finishing base %s" % stage)
	stage_finished.emit(stage)
	#progress.call_deferred()
	
func _on_current_base_stage_progressed(stage:Stage):
	print("progressing base %s" % stage)
	stage_progressed.emit(stage)
	
func _on_current_base_stage_nested_child_started(stage:Stage):
	print("starting nested %s" % stage)
	stage_started.emit(stage)
	
	
	#progress()
func _on_current_base_stage_nested_child_finished(stage:Stage):
	print("finishing nested %s" % stage)
	stage_finished.emit(stage)
	#progress.call_deferred()
	
func _on_current_base_stage_nested_child_progressed(stage:Stage):
	print("progressing nested %s" % stage)
	stage_progressed.emit(stage)
	
func _ready() -> void:
	g.main_ready.connect(_on_main_ready)
	
func _on_main_ready():
	setup()
	
func setup():
	g.order_manager.order_executed.connect(_on_order_manager_order_executed)
	g.game_over.connect(_on_game_over_or_won)
	g.game_won.connect(_on_game_over_or_won)
	
func _on_game_over_or_won():
	cancel_all()
	
## Remove all Stages
func cancel_all():
	var stages_to_cancel:Array[Stage] = stage_list.duplicate()
	for base_stage:Stage in stages_to_cancel:
		if base_stage.parent:
			pass
		base_stage.cancel()
	stage_list.clear()
		
	stages_to_cancel = queued_new_stages.duplicate()
	for queued_stage:Stage in stages_to_cancel:
		queued_stage.cancel()
	queued_new_stages.clear()
	
func _input(ev: InputEvent) -> void:
	if g.current_screen:
		return
		
func _on_order_manager_order_executed(order:Order):
	def_order_executed.call(order) #_deferred(order)


func def_order_executed(order:Order):
		
	# We just finished a base order so get reactions to it
	if order.base:
		#if order in g.order_manager.orders:
		
		# We may already have queued stages
		if not current_stage:
			add_new_stages()
		
		if stage_list or current_stage:
			g.order_manager.set_orders([])
		
	# No stages added so do Orders
	# progress() can also be called same time as _on_order_manager_order_executed
	# It also sets orders/stages, so only call if this hasn't happened
	# Otherwise we get double orders logged
	if not stage_list and not current_stage and not g.order_manager.orders:
		g.order_manager.add_new_base_orders()
		
	
		
