extends Control

class_name CardView

@export var highlight_colour_index:G.PaletteColour = G.PaletteColour.PURPLE
@export var deny_colour_index:G.PaletteColour = G.PaletteColour.PURPLE

## If set, small (suit) icons will be used
@export var use_small_icons:bool = false

## Actual card to show
@export var card:Card:set=_set_card
func _set_card(val:Card):
	card = val
	update_info()
	
## Whether or not to display the card or the background
var flipped_up:bool = true:get=_get_flipped_up,set=_set_flipped_up
func _get_flipped_up() -> bool:
	if not card:
		return false
	return _flipped_up
func _set_flipped_up(val:bool):
	flipped_up = val
var _flipped_up:bool = true
	
@export var front_bg:Texture2D = preload("res://res/gfx/card/card_front.tres")
@export var back_bg:Texture2D = preload("res://res/gfx/card/card_back.tres")
	
func update_info():
	if not flipped_up:
		%details.visible = false
		#if is_node_ready():
		#	Err.warn("No card found for CardView %s")
		%background.texture = back_bg
		return

	%background.texture = front_bg
	%details.visible = true
	%icon.texture = card.small_icon if use_small_icons else card.icon
	
	update_text()
		
## Called by update_info, override as required
func update_text():
	%cost.text = "%s" % card.use_cost
	%name.text = ""#card.short_name
	%id.text = "%d" % card.card_id
	


func _on_focus_entered() -> void:
	queue_redraw()
func _on_focus_exited() -> void:
	queue_redraw()
	
func _draw() -> void:
	# TODO replace
	if has_focus():
		var r:Rect2 = get_rect()
		r.position = Vector2.ZERO
		draw_rect(r, g.get_palette_colour(highlight_colour_index), false, 2)

	if card:
		var can_interact:bool = true
		# Bit of a hack
		if g.battle_screen:
			if not card.can_use():
				can_interact = false
		if not can_interact:
			draw_deny()

func draw_deny():
	draw_line(Vector2.ZERO, size, g.get_palette_colour(deny_colour_index), 4, false)
	
		
