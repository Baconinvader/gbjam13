extends Control

class_name PlayerHUD

var show_tween:Tween = null

## How long to show the HUD for by default
@export var default_show_time:float = 1.0

func _ready() -> void:
	_on_player_ready.call_deferred()
	visible = false
		
func _on_player_ready():
	%combatant.combatant = g.player.party_member
	g.player.money_changed.connect( _on_player_money_changed )
	g.player_party_member.info_updated.connect( show_for )
		
func _on_player_money_changed(_amount):
	show_for()
		
## Show HUD for a given amount of time
func show_for(time:float=default_show_time):
	if show_tween and show_tween.is_valid():
		end_show()
		
	visible = true
	show_tween = create_tween()# get_tree().create_tween().bind_node(g.main)
	show_tween.tween_interval(time)
	show_tween.tween_callback(end_show)
	
	
func end_show():
	visible = false
	show_tween.kill()
	show_tween = null
