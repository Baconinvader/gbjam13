extends Room

func _on_moved_to(from_dir:Vector2i):
	super(from_dir)
	Dlg.cat_convo_ended.connect(_on_cat_convo_ended)

func _on_boss_trigger_triggered(_trigger: Trigger, _triggerer: Entity, _first_trigger: bool, _first_turn_trigger: bool) -> void:
	%cat.position = %cat_spawn_marker.position
	%cat.visible = true
	
	Dlg.talk_to_cat("boss_enter")
	

func _on_cat_convo_ended(convo_name:String):
	match convo_name:
		"boss_enter":
			var cat_move_tween:Tween = create_tween()
			
			var diff:Vector2 = %cat_move_marker.position - %cat.position
			%cat.facing_dir =  %cat.get_closest_facing_dir(diff.normalized())
			cat_move_tween.tween_property(%cat, "position", %cat_move_marker.position, 1.0)
			cat_move_tween.finished.connect(_on_cat_move_tween_finished, CONNECT_ONE_SHOT)
		
		"boss_start":
			var battle_screen:BattleScreen = Screen.create_from_name("battle_screen")
			
			var cat_combatant:Combatant = Combatant.create_from_name("cat_enemy_combatant")
			
			battle_screen.setup_combatants([cat_combatant])
			battle_screen.start()
			g.battle_manager.ended.connect(_on_battle_manager_cat_ended, CONNECT_ONE_SHOT)
	
		"true_boss_start":
			var battle_screen:BattleScreen = Screen.create_from_name("battle_screen")
			
			var cat_combatant:Combatant = Combatant.create_from_name("true_cat_enemy_combatant")
			
			battle_screen.setup_combatants([cat_combatant])
			battle_screen.start()
			g.battle_manager.ended.connect(_on_battle_manager_true_cat_ended, CONNECT_ONE_SHOT)
	
		"true_boss_end":
			%cat.queue_free()
	
func _on_battle_manager_cat_ended(winner:String):
	if winner == g.player_combatant.side:
		Dlg.talk_to_cat("true_boss_start") 
		
func _on_battle_manager_true_cat_ended(winner:String):
	if winner == g.player_combatant.side:
		%boss_blocker.destroy()
		Dlg.talk_to_cat("true_boss_end") 
			
func _on_cat_move_tween_finished():
	%escape_blocker.position = %escape_blocker_marker.position
	Dlg.talk_to_cat("boss_start") 

func _on_win_trigger_triggered(_trigger: Trigger, _triggerer: Entity, _first_trigger: bool, _first_turn_trigger: bool) -> void:
	Dlg.set_text(load("res://dlg/dlg_win_game.dialogue"))
	g.text_box.dialogue_ended.connect(_on_win_dialogue_ended, CONNECT_ONE_SHOT)
	
func _on_win_dialogue_ended(_res:DialogueResource):
	var win_screen:WinScreen = Screen.create_from_name("win_screen")
	win_screen.start()
