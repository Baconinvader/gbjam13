extends Node

const SOUND_BASE_PATH:String = "res://res/sound/"


@onready var music_player_node:AudioStreamPlayer = $music_player

## Sounds played in this tick, used to prevent the same sound from being played twice in a given frame
var sounds_played_this_tick:Array[String] = []

## Get the AudioStreamPlayer with a given name, or attempt to create it if it doesn't exist
func get_or_load_sound_node(sound_name:String, dir:String, parent_node:Node) -> AudioStreamPlayer:
	var node:AudioStreamPlayer = parent_node.get_node_or_null(sound_name) as AudioStreamPlayer
	if node:
		return node
		
	else:
		# Attempt to add
		Err.warn("Sound node with name \"%s\" doesn't exist in parent (\"%s\"), attempted to add" % [sound_name, parent_node.get_path()], 0 )
		
		var sound_path_no_ext:String = SOUND_BASE_PATH+dir+"/"+sound_name
		var exts:Array[String] = ["wav", "mp3"]
		for ext:String in exts:
			var sound_path:String = sound_path_no_ext+"."+ext
			#sound_path = sound_path.replace(".import","")
			#sound_path = sound_path.replace(".remap","")
			if ResourceLoader.exists(sound_path):
				var new_sound_node:AudioStreamPlayer = AudioStreamPlayer.new()
				new_sound_node.name = sound_name
				parent_node.add_child(new_sound_node)
				
				#res://res/sound/music/music_area3.mp3
				#res://res/sound/music/music_area3.mp3
				
				var sound_stream:AudioStream = load(sound_path)
				new_sound_node.stream = sound_stream
				return new_sound_node

		Err.err("Unable to find sound of name \"%s\" (\"%s\") with ext %s" % [sound_name, sound_path_no_ext, exts])
		return null

## Simply play a sound
## If once_per_frame set, sound won't be played if it's already been played once this frame
func play(sound_name:String, once_per_frame:bool=false):
	if not sound_name:
		return
		
	var node:AudioStreamPlayer = get_or_load_sound_node(sound_name, "", $sounds)
	if node:
		node.volume_linear = g.master_vol * g.sfx_vol
		node.play()
	else:
		return
		
	if once_per_frame and sound_name in sounds_played_this_tick:
		return
	sounds_played_this_tick.append(sound_name)
		
## Stop the sound if it is currently playing
func stop(sound_name:String) -> bool:
	var node:AudioStreamPlayer = get_or_load_sound_node(sound_name, "", $sounds)
	if node and node.playing:
		node.stop()
		return true
	return false
	
## Currently playing music track name, if any
var current_music_name:String = ""

func play_music(music_name:String, vol:float=0.5):
	var node:AudioStreamPlayer = get_or_load_sound_node(music_name, "music", $music)
	if not node:
		return
		
	current_music_name = music_name
	music_player_node.volume_linear = vol * g.master_vol * g.music_vol
	if music_player_node.playing:
		music_player_node.stop()
	g.current_music_name = music_name
	g.current_music_vol = vol
	music_player_node.stream = node.stream
	
	music_player_node.play()
	
func stop_music():
	current_music_name = ""
	music_player_node.stop()
	
func _physics_process(_delta: float) -> void:
	sounds_played_this_tick.clear()


func _ready() -> void:
	g.vol_changed.connect(_on_vol_changed)

func _on_vol_changed(vol_cat:String, _old_val:float):
	if vol_cat == "master" or vol_cat == "music":
		music_player_node.stream_paused = true
		var new_vol:float =  g.current_music_vol * g.master_vol * g.music_vol
		music_player_node.volume_linear = new_vol
		music_player_node.stream_paused = false
