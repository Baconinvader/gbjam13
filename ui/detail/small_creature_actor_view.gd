extends CreatureActorView

class_name SmallCreatureActorView

## Border colour to display when a change in stages indicates the Creature is the currently active one
@export var selected_border_colour:Color = Color(0.5, 1.0, 1.0, 0.75)

@export var zero_health_line_colour:Color = Color.RED

## Width of lines to use when drawing border/zero-health
@export var selected_border_width:float = 8.0



# Whether a change in stages indicates the Creature is the currently active one
var is_active:bool = false:set=_set_is_active
func _set_is_active(val:bool):
	var old_val:bool = is_active
	is_active = val
	if old_val != is_active:
		is_active_changed.emit(self, old_val)
	queue_redraw()
	
## Emitted when is_active value changed
signal is_active_changed(view:SmallCreatureActorView, old_val:bool)

func _ready() -> void:
	super()
	if g.is_main_ready:
		_on_main_ready()
	else:
		g.main_ready.connect(_on_main_ready)
	

func _on_main_ready():
	setup()
	
func setup():
	g.stage_manager.stage_started.connect(_on_stage_manager_stage_started)

func _on_stage_manager_stage_started(stage:Stage):
	if not stage.obj or not creature: return
	if stage is AttackStage:
		if stage.creature == creature:
			is_active = true
		else:
			is_active = false
			
	elif stage is UseItemStage:
		if stage.creature == creature:
			is_active = true
		else:
			is_active = false

func update_info():
	super()
	show_footer = true

func _draw():
	if creature and is_zero_approx(creature.health):
		var r:Rect2 = get_rect()
		r.position = Vector2.ZERO
		draw_line(r.position, r.end, zero_health_line_colour, selected_border_width)
		draw_line(r.position + Vector2(r.size.x, 0.0), r.end - Vector2(r.size.x, 0.0), zero_health_line_colour, selected_border_width)
		
	if is_active:
		var r:Rect2 = get_rect()
		r.position = Vector2.ZERO
		draw_rect(r, selected_border_colour, false, selected_border_width)
		
