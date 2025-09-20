extends Node

const SAVE_BASE_PATH:String = "user://"
const SAVE_FOLDER_NAME:String = "saves"


## Save current game state to Resource
static func create_save() -> SaveData:
	var new_save:SaveData = SaveData.new()
	
	# Bit of a hack, don't save the player since it can cause weird freeing issues, etc
	var player_room:String = g.player.room.room_name
	new_save.player_data = g.player.save_data()
	g.main.take_player()
	
	
	new_save.level_data = g.level.save_data()
	new_save.flags = g.flags
	
	
	# Bit of a hack
	g.level.room_dict[player_room].add_entity(g.player, true, g.player.current_tile_pos)
	return new_save
	
## Load game state from Resource
static func load_from_save(dat:SaveData):
	# Bit of a hack
	g.main.take_player()
	
	g.level.load_data(dat.level_data)
	g.flags = dat.flags
	
	# Bit of a hack
	g.player.load_data(dat.player_data)
	var player_room:Room = g.level.room_dict[dat.player_data.custom_data["room_name"]]
	player_room.add_entity(g.player, true, dat.player_data.tile_pos)
	g.player.load_data_ready(dat.player_data)
	
	
## Save current game state to Resource and save that Resource to file
static func save_to_file(save_name:String) -> SaveData:
	var new_save:SaveData = create_save()
	new_save.resource_name = save_name
	
	var dir:DirAccess = DirAccess.open(SAVE_BASE_PATH)
	if not dir.dir_exists(SAVE_FOLDER_NAME):
		var err_code:Error = dir.make_dir(SAVE_FOLDER_NAME)
		if err_code != OK:
			Err.err("Making save dir failed with error code: %s" % [error_string(err_code) ])
			return new_save
			
	var path:String = "%s%s/save_%s.tres" % [SAVE_BASE_PATH, SAVE_FOLDER_NAME, save_name]
	
	var err_code:Error = ResourceSaver.save(new_save, path)
	if err_code != OK:
		Err.err("Save to \"%s\" failed with error code: %s" % [path, error_string(err_code) ])
	return new_save
	
static func load_from_file(save_name:String) -> bool:
	var path:String = "%s%s/save_%s.tres" % [SAVE_BASE_PATH, SAVE_FOLDER_NAME, save_name]
	
	if not ResourceLoader.exists(path):
		Err.err("No save found at \"%s\"" % path)
		return false
	var save_to_load:SaveData = load(path)
	load_from_save(save_to_load)
	return true
	
