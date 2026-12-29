extends Control
## A basic dialogue balloon for use with Dialogue Manager.

class_name TextBox

## The action to use for advancing the dialogue
@export var next_action: StringName = &"ui_accept"

## The action to use to skip typing the dialogue
@export var skip_action: StringName = &"ui_page_up"

## If set, box is shown/hidden based on whether there is a line
@export var hide_on_no_line:bool = false

## Whether or not this TextBox can grab focus
@export var can_have_focus:bool = true

## If set, only thing that can handle input (when visible)
@export var always_handle_input:bool = false

## If not set, progress arrow will always be hidden
@export var can_show_progress:bool = true

## If set, Character name prepended to text (to get original text)
@export var show_character_in_text:bool = false

## The dialogue resource
var resource: DialogueResource:
	set(val):
		var old_val:DialogueResource = resource
		#print("setting dlg res: ",val.resource_path if val else "---"," [",old_val.resource_path if old_val else "---", "]")
		resource = val
		if old_val and not resource:
			#if dialogue_line:
			dialogue_ended.emit(old_val)

## Temporary game states
var temporary_game_states: Array = []

## See if we are waiting for the player
var is_waiting_for_input: bool = false:
	set(val):
		var old_val:bool = is_waiting_for_input
		is_waiting_for_input = val
		if old_val and not val:
			finished_waiting_for_input.emit()
		elif val and not old_val:
			started_waiting_for_input.emit()
	
signal started_waiting_for_input()
signal finished_waiting_for_input()

## See if we are running a long mutation and should hide the balloon
var will_hide_balloon: bool = false

## A dictionary to store any ephemeral variables
var locals: Dictionary = {}

var _locale: String = TranslationServer.get_locale()

## The current line
var dialogue_line: DialogueLine:get=_get_dialogue_line,set=_set_dialogue_line
func _get_dialogue_line() -> DialogueLine:
	return dialogue_line
func _set_dialogue_line(value:DialogueLine):
	#print("setting dlg line: ",value.text if value else "---", "[",resource.resource_path if resource else "---","]")
	var old_val:DialogueLine = dialogue_line
		
	if value:
		if hide_on_no_line:
			visible = true
		dialogue_line = value
		## So we can have newlines
		dialogue_line.text = dialogue_line.text.replace("\\n","\n")
		if show_character_in_text and dialogue_line.character:
			dialogue_line.text = dialogue_line.character + ": " + dialogue_line.text
		apply_dialogue_line()
	else:
		
		if hide_on_no_line:
			# The dialogue has finished so hide the balloon
			visible = false
			#queue_free()
		
		resource = null
		dialogue_line = null # TODO Remove this?
		#dialogue_ended.emit(resource)
	dialogue_line_set.emit(old_val)

## Emitted whenever dialogue_line set
signal dialogue_line_set(old_line:DialogueLine)

		
signal dialogue_started(res:DialogueResource)
signal dialogue_ended(res:DialogueResource)

## A cooldown timer for delaying the balloon hide when encountering a mutation.
var mutation_cooldown: Timer = Timer.new()

## The base balloon anchor
@onready var balloon: Control = %Balloon

## The label showing the name of the currently speaking character
@onready var character_label: RichTextLabel = %CharacterLabel

## The label showing the currently spoken dialogue
@onready var dialogue_label: DialogueLabel = %DialogueLabel

## The menu of responses
@onready var responses_menu: DialogueResponsesMenu = %ResponsesMenu

## Indicator to show that player can progress dialogue.
@onready var progress: Polygon2D = %Progress


func _ready() -> void:
	balloon.hide()
	Engine.get_singleton("DialogueManager").mutated.connect(_on_mutated)

	# If the responses menu doesn't have a next action set, use this one
	if responses_menu.next_action.is_empty():
		responses_menu.next_action = next_action

	mutation_cooldown.timeout.connect(_on_mutation_cooldown_timeout)
	add_child(mutation_cooldown)

	g.reset.connect(_on_reset)
	
func _on_reset():
	resource = null
	dialogue_line = null


func _process(_delta: float) -> void:
	if not can_show_progress:
		progress.visible = false
		return
		
	if dialogue_line:
		progress.visible = not dialogue_label.is_typing and dialogue_line.responses.size() == 0

func _unhandled_input(_event: InputEvent) -> void:
	# Only the balloon is allowed to handle input while it's showing
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	## Detect a change of locale and update the current dialogue line to show the new language
	if what == NOTIFICATION_TRANSLATION_CHANGED and _locale != TranslationServer.get_locale() and is_instance_valid(dialogue_label):
		_locale = TranslationServer.get_locale()
		var visible_ratio = dialogue_label.visible_ratio
		self.dialogue_line = await resource.get_next_dialogue_line(dialogue_line.id)
		if visible_ratio < 1:
			dialogue_label.skip_typing()


## Start some dialogue
func start(dialogue_resource: DialogueResource, title: String, extra_game_states: Array = []) -> void:
	temporary_game_states = [self] + extra_game_states
	is_waiting_for_input = false
	
	resource = null # To emit signal
	resource = dialogue_resource
	self.dialogue_line = await resource.get_next_dialogue_line(title, temporary_game_states)
	dialogue_started.emit(resource)

## Apply any changes to the balloon given a new [DialogueLine].
func apply_dialogue_line() -> void:
	mutation_cooldown.stop()

	progress.hide()
	is_waiting_for_input = false
	if can_have_focus:
		balloon.focus_mode = Control.FOCUS_ALL
		balloon.grab_focus()

	character_label.visible = not dialogue_line.character.is_empty()
	character_label.text = tr(dialogue_line.character, "dialogue")

	dialogue_label.hide()
	dialogue_label.dialogue_line = dialogue_line

	responses_menu.hide()
	responses_menu.responses = dialogue_line.responses

	# Show our balloon
	balloon.show()
	will_hide_balloon = false

	dialogue_label.show()
	
	var txt:String = dialogue_line.text
	var next_id:String = dialogue_line.next_id

	if not dialogue_line.text.is_empty():
		dialogue_label.type_out()
		#idk why this exists surely it just makes everything visible?
		#await dialogue_label.finished_typing

	# Wait for input
	if not is_instance_valid(dialogue_line):
		# Can't figure out why this happens...
		next(next_id)
		return
		
	if dialogue_line.responses.size() > 0:
		balloon.focus_mode = Control.FOCUS_NONE
		responses_menu.show()
	elif dialogue_line.time != "":
		var time = dialogue_line.text.length() * 0.02 if dialogue_line.time == "auto" else dialogue_line.time.to_float()
		await get_tree().create_timer(time).timeout
		next(dialogue_line.next_id)
	else:
		is_waiting_for_input = true
		if can_have_focus:
			balloon.focus_mode = Control.FOCUS_ALL
			balloon.grab_focus()


## Go to the next line
func next(next_id: String) -> void:
	#print("next ",next_id,": ",dialogue_line.text if dialogue_line else "---", " -> ")

	#if not is_instance_valid(resource):
	#	print("no Res")
	self.dialogue_line = await resource.get_next_dialogue_line(next_id, temporary_game_states)
	#print("cur: ",dialogue_line.text if dialogue_line else "---")

#region Signals


func _on_mutation_cooldown_timeout() -> void:
	if will_hide_balloon:
		will_hide_balloon = false
		balloon.hide()


func _on_mutated(_mutation: Dictionary) -> void:
	if not _mutation.is_inline:
		is_waiting_for_input = false
		will_hide_balloon = true
		mutation_cooldown.start(0.1)

func _input(event: InputEvent) -> void:
	if always_handle_input and visible and resource and dialogue_line:
		_on_balloon_gui_input(event)
		get_viewport().set_input_as_handled()
		return
		
	if not can_have_focus:
		_on_balloon_gui_input(event)
		
	#if event is InputEventMouseButton:
	#	get_viewport().set_input_as_handled()
		
	

func _on_balloon_gui_input(event: InputEvent) -> void:
	# See if we need to skip typing of the dialogue
	if dialogue_label.is_typing:
		#var mouse_was_clicked: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()
		var skip_button_was_pressed: bool = skip_action and event.is_action_pressed(skip_action)
		if skip_button_was_pressed:
			get_viewport().set_input_as_handled()
			dialogue_label.skip_typing()
			#print("skip")
			return

	if not is_waiting_for_input: return
	if not is_instance_valid(dialogue_line): return
	if dialogue_line.responses.size() > 0: return

	# When there are no response options the balloon itself is the clickable thing
	if can_have_focus:
		get_viewport().set_input_as_handled()

	#if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
	#	next(dialogue_line.next_id)
	if next_action and event.is_action_pressed(next_action):
		if get_viewport().gui_get_focus_owner() == balloon or not can_have_focus:
			next(dialogue_line.next_id)
		
## Whether or not the dialogue can be progressed
func can_do_next() -> bool:
	if dialogue_label.is_typing:
		if skip_action and Input.is_action_pressed(skip_action):
			return false
			
	if not is_waiting_for_input: return false
	if not is_instance_valid(dialogue_line): return false
	if dialogue_line.responses.size() > 0: return false
	
	return true

## Whether or not dialogue can currently be skipped
func can_do_skip() -> bool:
	if not dialogue_label.is_typing:
		return false
	return true


func _on_responses_menu_response_selected(response: DialogueResponse) -> void:
	next(response.next_id)


#endregion


func _on_dialogue_label_spoke(_letter: String, _letter_index: int, _speed: float) -> void:
	Sound.play("dialog_character_reveal", true)
