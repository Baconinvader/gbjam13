extends Entity

class_name Hazard

## Damage done when touching the Hazard
@export var damage:float = 1.0
## Luck removed when touching the Hazard
@export var luck_decrease:float = 1.0

## If set, Hazard will be destroyed when it first is applied to player
@export var destroy_on_apply:bool = true

func _ready() -> void:
	super()
	_on_player_ready.call_deferred()
	
func _on_player_ready():
	g.player.tile_changed.connect(_on_player_tile_changed)

func _on_player_tile_changed(_old_tile:Vector2i):
	if g.player.tile_pos == tile_pos:
		apply()
		
## Actually apply the effects of this Hazard.
## Override as required
func apply():
	if not is_zero_approx(damage):
		g.player_combatant.do_damage(damage, self)
	if not is_zero_approx(luck_decrease):
		g.player_combatant.change_luck(-luck_decrease)
	if destroy_on_apply:
		destroy()

func update_player_action():
	super()
