extends Node2D

class_name Effect

const BASE_EFFECTS_GFX_PATH:String = "res://res/gfx/effects/"

@export var lifetime:float = 1.0

## How much to move the Effect over the course of the Effect
@export var move_vec:Vector2 = Vector2.ZERO
@export var text:String = ""

## Colour of Effect text
@export var text_colour:Color = Color.WHITE

## Colour of Effect sprite
@export var sprite_colour:Color = Color.WHITE

## If set, the Effect will tween it's sprite colour between sprite_colour and sprite_end_colour
@export var has_sprite_end_colour:bool = false
@export var sprite_end_colour:Color = Color.WHITE

## Offset of Effect sprite at start
@export var start_offset:Vector2 = Vector2.ZERO
## Offset of Effect sprite at end of lifetime
@export var end_offset:Vector2 = Vector2.ZERO

## If set, animation frames played in reverse
@export var reverse_frames:bool = false

# Called when lifetime ends
signal finished

@export var frames:SpriteFrames:set=_set_frames
func _set_frames(val:SpriteFrames):
	frames = val
	if frames:
		$sprite.frames = val
		$sprite.visible = true
	else:
		$sprite.visible = false

func _ready():
	frames = frames
	
	# If lifetime == -1.0, then use whatever the default animation length
	var use_default_lifetime:bool = true if is_equal_approx(lifetime, -1.0) else false
		
	if frames:
		var frame_speed:float = frames.get_animation_speed($sprite.animation)
		var frame_count:float = frames.get_frame_count($sprite.animation)
		var frame_duration:float = 1.0 / frame_speed#frames.get_frame_duration($sprite.animation, 0)
			
		var anim_time:float = frame_duration * float(frame_count)
		if use_default_lifetime:
			lifetime = anim_time
			if reverse_frames:
				$sprite.play_backwards("default")
			else:
				$sprite.play("default")
		else:
			if reverse_frames:
				$sprite.play_backwards("default", anim_time / lifetime)
			else:
				$sprite.play("default")
				
		$sprite.modulate = sprite_colour
		if has_sprite_end_colour:
			var sprite_colour_tween:Tween = create_tween()
			sprite_colour_tween.tween_property($sprite, "modulate", sprite_end_colour, lifetime)

		$sprite.position = start_offset
		if start_offset != end_offset:
			var sprite_offset_tween:Tween = create_tween()
			sprite_offset_tween.tween_property($sprite, "position", end_offset, lifetime)

	$lifetime.wait_time = lifetime
	$lifetime.start()

	if text:
		$text.visible = true
		$text.text = text
		$text.add_theme_color_override("font_color",text_colour)
	else:
		$text.visible = false
	
func _process(delta: float) -> void:
	position += move_vec*delta
	var time_frac:float = $lifetime.time_left / $lifetime.wait_time
	
	var fade_start:float = 0.4
	if time_frac < fade_start:
		var fade_frac = (time_frac-fade_start) / (1.0 - fade_start)
		$text.modulate.a = fade_frac
		
	

func _on_lifetime_timeout() -> void:
	queue_free()
	
func _exit_tree() -> void:
	finished.emit()

static func make_effect(frames_name:String, pos:Vector2, parent:Node=null, move_vec:Vector2=Vector2.ZERO, lifetime:float=-1.0) -> Effect:
	var effect:Effect = load("res://effects/effect.tscn").instantiate()
	effect.position = pos
	effect.lifetime = lifetime
	effect.move_vec = move_vec
	var frames:SpriteFrames = ResourceLoader.load(BASE_EFFECTS_GFX_PATH + frames_name + "_frames" + ".tres")
	effect.frames = frames
	if parent:
		parent.add_child(effect)
	else:
		g.room.effects.add_child(effect)
	return effect
	
## Version of make_effect with more parameters
static func make_detailed_effect(frames_name:String, pos:Vector2, parent:Node=null, lifetime:float=-1.0,
 			start_offset:Vector2=Vector2.ZERO, end_offset:Vector2=Vector2.ZERO,
			start_colour:Color=Color.WHITE, end_colour:Color=Color.WHITE, reverse:bool=false):
	var effect:Effect = load("res://effects/effect.tscn").instantiate()
	effect.position = pos
	effect.lifetime = lifetime
	effect.reverse_frames = reverse
	
	effect.sprite_colour = start_colour
	if start_colour != end_colour:
		effect.has_sprite_end_colour = true
	effect.sprite_end_colour = end_colour
	
	effect.start_offset = start_offset
	effect.end_offset = end_offset
	
	var frames:SpriteFrames = ResourceLoader.load(BASE_EFFECTS_GFX_PATH + frames_name + "_frames" + ".tres")
	effect.frames = frames
	if parent:
		parent.add_child(effect)
	else:
		g.room.effects.add_child(effect)
	return effect

## Create an effect overtop a specific tile
static func make_tile_effect(frames_name:String, tp:Vector2i) -> Effect:
	var pos:Vector2 = g.room.pos_from_tile(tp)
	return make_effect(frames_name, pos, null, Vector2.ZERO, -1.0)
	

static func make_text_effect(text:String, colour:Color, pos:Vector2, parent:Node=null, move_vec:Vector2=Vector2(0,-24.0), lifetime:float=0.6):
	var effect:Effect = load("res://effects/effect.tscn").instantiate()
	effect.position = pos
	effect.lifetime = lifetime
	effect.move_vec = move_vec
	effect.text = text
	effect.text_colour = colour
	
	effect.frames = null
	if parent:
		parent.add_child.call_deferred(effect)
	else:
		# Do check in case e.g. player dies
		if g.room:
			g.room.effects.add_child(effect)
		
	return effect
