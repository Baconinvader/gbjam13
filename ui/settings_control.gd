extends Control

class_name SettingsControl

var highlighted:bool = false:
	set(val):
		highlighted = val
		if highlighted:
			%highlight_marker.visible = true
		else:
			%highlight_marker.visible = false
		queue_redraw()

@export var highlight_colour_index:G.PaletteColour = G.PaletteColour.DARK_PURPLE
@export var setting_name:String:
	set(val):
		setting_name = val
		
		
@export_multiline var description:String
		
signal val_changed(control:SettingsControl, old_val)

func _ready() -> void:
	update_info()
	highlighted = highlighted

## Whether or not highlighting can occur
func can_highlight() -> bool:
	if not visible:
		return false
	return true

func update_info():
	%name.text = setting_name

func _draw() -> void:
	if highlighted:
		var r:Rect2 = get_rect()
		r.position = Vector2.ZERO
		#draw_rect(r, g.get_palette_colour(highlight_colour_index), false, 2)
