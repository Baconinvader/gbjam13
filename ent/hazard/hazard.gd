extends Entity

class_name Hazard

## Damage done when touching the Hazard
@export var damage:float = 1.0
## Luck removed when touching the Hazard
@export var luck_decrease:float = 1.0

## If set, Hazard will be destroyed when it first is applied to player
@export var destroy_on_apply:bool = true

## If set, override normal static sprite tex
@export var static_sprite_override:Texture2D = null:set=_set_static_sprite_override
func _set_static_sprite_override(val:Texture2D):
	static_sprite_override = val
	if static_sprite_override and get_node_or_null("static_sprite"):
		%static_sprite.texture = static_sprite_override

func _ready() -> void:
	super()
	_on_player_ready.call_deferred()
	
func _on_player_ready():
	_on_player_added_to_room(null)
	g.player.added_to_room.connect(_on_player_added_to_room)
	
func _on_player_added_to_room(_old_room:Room):
	if g.player.room == room:
		if not g.player.tile_changed.is_connected(_on_player_tile_changed):
			g.player.tile_changed.connect(_on_player_tile_changed)
	else:
		if g.player.tile_changed.is_connected(_on_player_tile_changed):
			g.player.tile_changed.disconnect(_on_player_tile_changed)

func _on_player_tile_changed(_old_tile:Vector2i):
	if g.player.tile_pos == tile_pos:
		apply()
		
## Actually apply the effects of this Hazard.
## Override as required
func apply():
	Sound.play("damage")
	Effect.make_effect("damage_effect", position, null)
	if not is_zero_approx(damage):
		g.player_party_member.do_damage(damage, self)
		if g.player_party_member.health <= 0:
			g.player.finish_die()
	if not is_zero_approx(luck_decrease):
		g.player_party_member.change_luck(-luck_decrease)
	if destroy_on_apply:
		destroy()

func update_player_action():
	super()
