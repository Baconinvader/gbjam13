extends Entity

class_name Trigger

## Determines when Trigger is actually triggered
enum TriggerType {
	SINGLE=0, ## Triggered only once when first entered
	ENTER=1, ## Triggered whenever entered
	MOVE=2, ## Triggered whenever player moves
	ACTION=3 ## Triggered whenever action pressed
}

## If set, show debug information
const DEBUG:bool = false
@export var debug_tile_colour:Color = Color(1.0, 0.0, 0.0, 0.75)
@export var debug_font:Font = ThemeDB.get_project_theme().default_font
@export var debug_font_size:int = 11


## TODO improve/optimise (compile tile shape tile checks?)
## The CollisionShape2D used for this Trigger
## Must be set via export since I'm too stupid to figure out how to do it via children
@export var trigger_col_shape:CollisionShape2D:set=_set_trigger_col_shape
func _set_trigger_col_shape(val:CollisionShape2D):
	if val != trigger_col_shape:
		trigger_col_shape = val
		if trigger_col_shape:
			trigger_shape = trigger_col_shape.shape
		else:
			trigger_shape = null

## If set and trigger type is TriggerType.ACTION, this action must be pressed to do the trigger
@export var trigger_action:String = "a"

## do_trigger will only occur if this is set
@export var enabled:bool = true

## Whether or not to still update triggerers (but not call do_trigger) when this Trigger is not enabled
@export var update_triggerers_on_disabled:bool = true

## The Shape2D of the CollisionShape2D used for this trigger
## Set via trigger_col_shape
var trigger_shape:Shape2D:set=_set_trigger_shape
func _set_trigger_shape(val:Shape2D):
	trigger_shape = val
	update_shape_tiles()
	
## Update the tiles this Trigger covers
func update_shape_tiles():
	shape_tiles.clear()
	if not trigger_col_shape:
		return
	
	var tile_shape:RectangleShape2D = RectangleShape2D.new()
	tile_shape.size = g.TS
	
	var tile_trans:Transform2D
	# Work out which tiles are within the shape using their center points
	var this_trans:Transform2D = trigger_col_shape.get_transform() * get_transform()
	var r:Rect2 = trigger_shape.get_rect()
	r.position += this_trans.origin
	for tx:int in range( floori(r.position.x/g.TW), ceili(r.end.x/g.TW) ):
		for ty:int in range( floori(r.position.y/g.TH), ceili(r.end.y/g.TH) ):
			var tp:Vector2 = Vector2( (float(tx)+0.5)*g.TW, (float(ty)+0.5)*g.TH)
			tile_trans = Transform2D(0.0, tp)
			
			var is_col:bool = trigger_shape.collide(this_trans, tile_shape, tile_trans)
			if is_col:
				shape_tiles.append(Vector2i(tx,ty) )
	
## Array of tiles this Trigger's shape covers
var shape_tiles:Array[Vector2i] = []
	
## Whether or not to trigger on player in bounds
## TODO improve with multiple object types in bitmask
@export var scan_player:bool = true

## Determines when Trigger is actually triggered
@export var trigger_type:TriggerType = TriggerType.SINGLE
	
## If set, Trigger will trigger once for each valid triggering object per turn
## Otherwise it will only trigger a maximum of once per turn
@export var trigger_multiple_times_per_turn:bool = false
## Whether this Trigger has been triggered at least once this turn
var triggered_this_turn:bool = false
	
## Whether or not the Trigger has been triggered at least once
var has_triggered_once:bool = false

## If not set, Trigger can't be triggered if the level_info cleared
## property has been set
@export var can_trigger_if_level_cleared:bool = false

## If set, will not trigger if player has died
@export var only_trigger_on_first_run:bool = true

## List of Entities that have triggered this Trigger
var triggerers:Array[Entity] = []
## List of Entities that had triggered this Trigger last turn
var old_triggerers:Array[Entity] = []

## Emitted whenever triggering actually occurs
signal triggered(trigger:Trigger, triggerer:Entity, first_trigger:bool, first_turn_trigger:bool)
	
## Emitted whenever a triggerer added or removed
signal triggerers_changed(added:Array[Entity], removed:Array[Entity])
	
func _ready():
	pass

func update_player_action():
	super()
	triggered_this_turn = false
	if enabled or update_triggerers_on_disabled:
		scan_tiles()
	else:
		old_triggerers = triggerers.duplicate()
		triggerers.clear()
	if DEBUG:
		queue_redraw()
		
		

## Check to see if triggering should occur
## Called in update_turns
func scan_tiles():
	if trigger_type == TriggerType.SINGLE and has_triggered_once:
		return
	if (g.player_deaths > 0 or g.finished_game) and only_trigger_on_first_run:
		return
		
	old_triggerers = triggerers.duplicate()
	triggerers.clear()
	
	
	if shape_tiles:
		var ptd:PerTileData
		for tp:Vector2i in shape_tiles:
			ptd = room.get_per_tile_data(tp)
			## TODO optimise by checking ahead of time
			if not ptd:
				if scan_player:
					if g.player.tile_pos == tp:
						add_triggerer(g.player)
				continue
			for ent:Entity in ptd.entities:
				if ent is Player and scan_player:
					add_triggerer(ent)
			
	var added:Array[Entity] = []
	var removed:Array[Entity] = []
	for old_triggerer:Entity in old_triggerers:
		if not old_triggerer in triggerers:
			removed.append(old_triggerer)
			
	for new_triggerer:Entity in triggerers:
		if not new_triggerer in old_triggerers:
			added.append(new_triggerer)
			
	if not added.is_empty() or not removed.is_empty():
		triggerers_changed.emit(added, removed)

			
				
				
## Add a triggerer and trigger if needed
## Returns whether trigger was performed
func add_triggerer(ent:Entity) -> bool:
	var i:int = triggerers.rfind(ent)
	if i != -1:
		return false #Entity already in trigger list
	triggerers.append(ent)
	
	# Already triggered
	if triggered_this_turn and not trigger_multiple_times_per_turn:
		return false
	
	match trigger_type:
		TriggerType.SINGLE:
			if not has_triggered_once:
				do_trigger(ent)
				return true
		TriggerType.ENTER:
			if not ent in old_triggerers:
				do_trigger(ent)
				return true
		TriggerType.MOVE:
			do_trigger(ent)
			return true
		TriggerType.ACTION:
			return false
	return false
				
## Actually perform the trigger action
func do_trigger(triggerer:Entity):
	triggered.emit(self, triggerer, not has_triggered_once, not triggered_this_turn)
	triggered_this_turn = true
	has_triggered_once = true
		
func _input(ev: InputEvent) -> void:
	if trigger_type != TriggerType.ACTION or not trigger_action:
		return
		
	if ev.is_action_pressed(trigger_action):
		do_trigger_action()
		
func do_trigger_action():
	for triggerer:Entity in triggerers:
		do_trigger(triggerer)
		
		
func _draw() -> void:
	if not DEBUG:
		return
		
	var tile_rect:Rect2 = Rect2(0,0,g.TW,g.TH)
	var ptd:PerTileData
	for tp:Vector2i in shape_tiles:
		var real_pos:Vector2 = (Vector2(tp)*g.TS) - position
		tile_rect.position = real_pos
		draw_rect(tile_rect, debug_tile_colour, true)
		ptd = room.get_per_tile_data(tp)
		
		var triggerers_in_tile:int = 0
		var entities_size:int = 0
		
		if ptd:
			triggerers_in_tile = 0
			entities_size = ptd.entities.size()
			for ent:Entity in ptd.entities:
				if ent in triggerers:
					triggerers_in_tile += 1
		
		if debug_font:
			var debug_str:String = "%s/%s" % [triggerers_in_tile, entities_size]
			draw_string(debug_font, tile_rect.position + Vector2(0.0, g.TH*0.45), debug_str,HORIZONTAL_ALIGNMENT_CENTER, 0, debug_font_size)

			debug_str = "%d,%d" % [tp.x, tp.y]
			draw_string(debug_font, tile_rect.position + Vector2(0.0, g.TH*0.95), debug_str,HORIZONTAL_ALIGNMENT_CENTER, 0, debug_font_size)


func _on_entity_tile_changed(old_tile: Vector2i) -> void:
	super(old_tile)
	update_shape_tiles()

func get_save_props() -> Array[String]:
	var props:Array[String] = super()
	props.append_array([
		"triggered_this_turn",
		"has_triggered_once"
		])
	return props
