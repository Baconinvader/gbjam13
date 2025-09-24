extends TextBox

class_name MainTextBox

## Background to use when there is a speaker
@export var bg_speaker:Texture2D = preload("res://res/gfx/ui/main_text_box_bg_no_speaker.tres")#preload("res://res/gfx/ui/main_text_box_bg.tres")

## Background to use when there is no speaker
@export var bg_no_speaker:Texture2D = preload("res://res/gfx/ui/main_text_box_bg_no_speaker.tres")

## Background to use when the speaker is the player
@export var bg_player_speaker:Texture2D = preload("res://res/gfx/ui/main_text_box_bg_player_speaker.tres")

func apply_dialogue_line() -> void:
	super()
	var character_name:String = dialogue_line.character
	if character_name == g.player_name:
		%background.texture = bg_player_speaker
		var offset:int = 100
		%text_container.set("size", Vector2(offset,64) )
		%text_container.set("position", Vector2(160-offset,84))
		
		%speaker_bg.visible = true
	else:
		%text_container.set("size", Vector2(160,64) )
		%text_container.set("position", Vector2(0,80))
		
		if character_name:
			#if character_name == "Cat":
			#	Sound.play("meow")
			%background.texture = bg_speaker
			%speaker_bg.visible = true
		else:
			%background.texture = bg_no_speaker
			%speaker_bg.visible = false
	#%text_container.position.y = 80
