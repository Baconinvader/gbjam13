extends Control

class_name PlayerHUD

var show_tween:Tween = null

## How long to show the HUD for by default
@export var default_show_time:float = 1.0

func _ready() -> void:
	_on_player_ready.call_deferred()
	visible = false
		
func _on_player_ready():
	%combatant.combatant = g.player.combatant
	g.player.money_changed.connect( show_for )
	g.player_combatant.info_updated.connect( show_for )
		
## Show HUD for a given amount of time
func show_for(time:float=default_show_time):
	if show_tween and show_tween.is_running():
		end_show()
		show_tween.kill()
		
	visible = true
	show_tween = create_tween()
	show_tween.tween_interval(time)
	show_tween.tween_callback(end_show)
	
func end_show():
	visible = false
		
