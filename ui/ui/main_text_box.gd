extends TextBox

class_name MainTextBox

## List of all previous DialogueLine texts
var history_lines:Array[String]
## Single String containing all history_lines
var history:String = "":set=_set_history
func _set_history(val:String):
	history = val
	
## If not set, next button will be disabled
@export var next_button_enabled:bool = true
	
@onready var seconds_per_step:float = dialogue_label.seconds_per_step
@onready var seconds_per_pause_step:float = dialogue_label.seconds_per_pause_step
## How much to increase speed by when fast forward held
@export var ff_seconds_per_step:float = 0.01
@export var ff_seconds_per_pause_step:float = 0.1
	
## Whether or not the fast-forward button is currently pressed
var fast_forward_button_pressed:bool:get=_get_fast_forward_button_pressed
func _get_fast_forward_button_pressed() -> bool:
	if %next_button.disabled:
		return false
	
	if not Input.is_mouse_button_pressed(%fast_forward_button.button_mask):
		var ff_key:InputEventKey = %fast_forward_button.shortcut.events[0]
		if not ff_key.pressed:
			return false
			
	var ff_rect:Rect2 = %fast_forward_button.get_global_rect()
	var mp:Vector2 = get_global_mouse_position()
	if not ff_rect.has_point(mp):
		return false
		
	return true
	
## Last full text in DialogueLabel
var last_text:String = "":set=_set_last_text
func  _set_last_text(val:String):
	var old_val:String = last_text
	if old_val != val: Sound.play("dialog_new_line")
	last_text = val
	print("last: \"%s\"->\"%s\"" % [old_val, val])
	
	add_to_history(old_val)

## Stage currently being displayed, if any
var current_stage:Stage = null:set=_set_current_stage
func _set_current_stage(val:Stage):
	var old_val:Stage = current_stage
	if old_val == val:
		return
	if current_stage:
		current_stage.progressed.disconnect(_on_current_stage_progressed)
	current_stage = val
	if current_stage:
		current_stage.progressed.connect(_on_current_stage_progressed)
		
	update_next_button()
	current_stage_changed.emit(old_val)

## Emitted when current stage changed
signal current_stage_changed(old_val:Stage)

## Make sure to set
var order_view_list:OrderViewList = null:set=_set_order_view_list
func _set_order_view_list(val:OrderViewList):
	if order_view_list:
		order_view_list.order_executed.disconnect(_on_order_view_list_order_executed)
	order_view_list = val
	if order_view_list:
		order_view_list.order_executed.connect(_on_order_view_list_order_executed)
	

func _ready():
	g.main_ready.connect(_on_main_ready)
	
	
	
func _on_main_ready():
	setup()
	
func setup():
	# Hookup manager
	g.stage_manager.stage_started.connect(_on_stage_manager_stage_started)
	g.stage_manager.stage_finished.connect(_on_stage_manager_stage_finished)
	g.order_manager.order_executed.connect(_on_order_manager_order_executed)
	g.order_manager.orders_set.connect(_on_order_manager_orders_set)
	g.game_over.connect(_on_game_over_or_won)
	g.game_won.connect(_on_game_over_or_won)
	order_view_list = g.order_view_list
	
func _on_reset():
	super()
	clear_history()
	
func _on_game_over_or_won():
	clear_history()
	
func _unhandled_input(_event: InputEvent) -> void:
	# Override input stealing
	pass
	
func apply_dialogue_line() -> void:
	var old_responses:Array = responses_menu.responses
	super()
	var new_responses:Array = responses_menu.responses
	
	if old_responses == new_responses:
		return
	
	# Set Orders if responses set
	var order_names:Array[String] = []
	for response_item in new_responses:
		var response:DialogueResponse = response_item#.get_meta("response")
		order_names.append(response.text)
		
	if order_names:
		g.order_manager.set_order_names(order_names)
	
func _on_order_view_list_order_executed(order:Order):
	pass
	
func _on_order_manager_order_executed(order:Order):
	var response:DialogueResponse = get_response_from_order(order)
	#if not response:
	#	Err.err("Unable to find corresponding DialogueResponse for Order %s" % order)
	if response:
		responses_menu.select_response(response)
		
	var order_text:String = "Executed: %s." % order.pretty_order_name
	Dlg.set_text(order_text, true)

func _on_order_manager_orders_set(_old_orders:Array[Order]):
	update_next_button()
		
	if g.order_manager.orders:
		
		var orders_text:String = "Orders Updated."# (%d) (%s)" % [g.order_manager.orders.size(), g.order_manager.orders]
		# Bit of a hack, sometimes orders updated twice at the end of stages
		if dialogue_label.text != orders_text:
			Dlg.set_text(orders_text)
			print("updating orders: %d) (%s)" % [g.order_manager.orders.size(), g.order_manager.orders])
	
## Update whether next button is disabled or not
func update_next_button():
	if not next_button_enabled:
		%next_button.disabled = false
	else:
		if g.order_manager.orders and not g.stage_manager.current_base_stage:
			%next_button.disabled = true
		else:
			%next_button.disabled = false
			
	#%fast_forward_button.disabled = %next_button.disabled
	

## Get the corresponding DialogueResponse from an Order
func get_response_from_order(order:Order):
	var response_menu_items:Array = responses_menu.get_menu_items()
	for item in response_menu_items:
		var response:DialogueResponse = item.get_meta("response")
		if response and response.text == order.order_response_text:
			return response
	return null
	
#func _on_responses_menu_response_selected(response: DialogueResponse) -> void:
#	next(response.next_id)
	
func _input(ev: InputEvent) -> void:
	if g.current_screen: return
	if not dialogue_label.is_typing:
		if next_action and ev.is_action_pressed(next_action):
			print("progressing")
			g.stage_manager.progress()
	super(ev)
	
func _on_stage_manager_stage_started(stage:Stage):
	print("(started) main tb current stage",current_stage," -> ",stage)
	print("actual current: ",g.stage_manager.current_stage)
	current_stage = stage
	if current_stage:
		var start_text:String = current_stage.get_text()
		if start_text:
			Dlg.set_text(start_text)
	
	if fast_forward_button_pressed:
		fast_forward.call_deferred()
	
func _on_stage_manager_stage_finished(stage:Stage):
	print("(child finished) main tb current stage",current_stage," -> ",stage.parent)
	print("actual current: ",g.stage_manager.current_stage)
	if not stage.parent or stage.parent.is_finished or stage.parent.is_cancelled or stage.parent.should_cancel(): return
	
	current_stage = stage.parent
	if current_stage:
		var parent_stage_text:String = current_stage.get_text()
		if parent_stage_text:
			Dlg.set_text(parent_stage_text)

func _on_current_stage_progressed(stage:Stage):
	# Use stage instead of current_stage as current_stage may change when executing progressed calls
	
	if stage.use_dialogue_res:
		var new_res:DialogueResource = stage.get_res()
		print("new res: ",new_res)
		Dlg.set_text(new_res)
	else:
		var new_text:String = stage.get_text()
		if new_text:
			print("new text: ",new_text)
			Dlg.set_text(new_text)
		else:
			print("no new text, def prog")
			g.stage_manager.progress.call_deferred()

func _on_dialogue_ended(res: DialogueResource) -> void:
	print("finished dlg reveal")
	g.stage_manager.finish_reveal()
	

func _on_next_button_pressed() -> void:
	#var sm = g.stage_manager
	var called_next:bool = false
	if can_do_next():
		called_next = true
		update_text_speed()
		next(dialogue_line.next_id)
	
	# is_typing will be true after next() called
	if not dialogue_label.is_typing:
		g.stage_manager.progress()
	
	# Make sure not to start and then immediately skip next dialogue line
	elif not called_next and can_do_skip():
		get_viewport().set_input_as_handled()
		dialogue_label.skip_typing()


func _on_fast_forward_button_pressed() -> void:
	if not %next_button.disabled:
		fast_forward()

## Perform any actions/checks relating to fast forwarding
func fast_forward():
	if not dialogue_label.is_typing:
		if can_do_next():
			next(dialogue_line.next_id)

		# is_typing will be true after next() called
		if not dialogue_label.is_typing:
			g.stage_manager.progress()



## Add a new line to the history
func add_to_history(val:String):
	#if g.current_screen: return
	history_lines.append(val)
	
	var line:String = "\n" + val
	
	history += val
	%history_label.add_text(line)
	
## Clear all info on history
func clear_history():
	history_lines.clear()
	history = ""
	Sound.play("dialog_history_clear")
	%history_label.text = ""

func _on_dialogue_line_set(old_line: DialogueLine) -> void:
	var game_res := resource as GameDialogueResource
	if not game_res:return
	if game_res.progress_on_finish:
		var next_line = await DialogueManager.get_next_dialogue_line(game_res, dialogue_line.next_id)
		if not next_line:
			g.stage_manager.progress()



func _on_dialogue_label_finished_typing() -> void:
	#last_text = dialogue_label.text
	update_text_speed()
	if fast_forward_button_pressed:
		fast_forward.call_deferred()
	

func _on_dialogue_label_started_typing() -> void:
	last_text = dialogue_label.text
	update_text_speed()


## Update text reveal rate based on fast-forward, etc
func update_text_speed():
	if fast_forward_button_pressed:
		dialogue_label.seconds_per_step = ff_seconds_per_step
		dialogue_label.seconds_per_pause_step = ff_seconds_per_pause_step
	else:
		dialogue_label.seconds_per_step = seconds_per_step
		dialogue_label.seconds_per_pause_step = seconds_per_pause_step

func _on_started_waiting_for_input() -> void:
	if not resource: return
	var game_resource := resource as GameDialogueResource
	if not game_resource or not game_resource.progress_on_line_finish: return
	
	g.stage_manager.progress()
		


func _on_clear_history_button_pressed() -> void:
	clear_history()
