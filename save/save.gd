extends Node

const SAVE_BASE_PATH:String = "user://"
const SAVE_FOLDER_NAME:String = "saves"
const SAVE_PREFIX:String = "save"
const SAVE_INFO_PREFIX:String = "info"

const DEBUG:bool = true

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
	
	#Time.get_time_string_from_system(),
	
	var ts:String = Time.get_time_string_from_system()
	var ts_segs:PackedStringArray = ts.split(":")
	var hr:String = ts_segs[0].pad_zeros(2)
	var min:String = ts_segs[1].pad_zeros(2)
	var info:String = "%s:%s Lvl:%d, Keys:%d" % [hr, min, g.player_party_member.level.level, g.player.inventory.amount_from_name("Key")]
	new_save.info = info
	
	return new_save
	
## Load game state from Resource
static func load_from_save(dat:SaveData):
	if DEBUG: print("load ",dat.resource_path)
	if not g.level:
		g.reset.emit()
		
	# Bit of a hack
	g.main.take_player()
	
	g.level.load_data(dat.level_data)
	g.flags = dat.flags
	
	# Bit of a hack
	g.player.load_data(dat.player_data)
	var player_room:Room = g.level.room_dict[dat.player_data.custom_data["room_name"]]
	player_room.add_entity(g.player, true, dat.player_data.tile_pos)
	g.player.load_data_ready(dat.player_data)
	
	g.save_loaded.emit(dat)
	
## Get full path for a save given it's name
static func get_save_path(save_name:String) -> String:
	var path:String = "%s%s/%s_%s.tres" % [SAVE_BASE_PATH, SAVE_FOLDER_NAME, SAVE_PREFIX, save_name]
	return path
	
## Get full path for save info given it's name
static func get_save_info_path(save_name:String) -> String:
	var path:String = "%s%s/%s_%s.tres" % [SAVE_BASE_PATH, SAVE_FOLDER_NAME, SAVE_INFO_PREFIX, save_name]
	return path
	
## Save current game state to Resource and save that Resource to file
static func save_to_file(save_name:String) -> SaveData:
	if DEBUG: print("save to file ",save_name)
	var new_save:SaveData = create_save()
	new_save.resource_name = save_name
	
	var dir:DirAccess = DirAccess.open(SAVE_BASE_PATH)
	if not dir.dir_exists(SAVE_FOLDER_NAME):
		var err_code:Error = dir.make_dir(SAVE_FOLDER_NAME)
		if err_code != OK:
			Err.err("Making save dir failed with error code: %s" % [error_string(err_code) ])
			return new_save
			
	var path:String = get_save_path(save_name)
	var err_code:Error = ResourceSaver.save(new_save, path)
	if err_code != OK:
		Err.err("Save to \"%s\" failed with error code: %s" % [path, error_string(err_code) ])
	
	var info_path:String = get_save_info_path(save_name)
	var info:SaveInfoData = SaveInfoData.new()
	info.info = new_save.info
	err_code = ResourceSaver.save(info, info_path)
	if err_code != OK:
		Err.err("Info Save to \"%s\" failed with error code: %s" % [info_path, error_string(err_code) ])
	
	
	return new_save
	
static func load_info_from_file(save_name:String) -> SaveInfoData:
	var path:String = get_save_info_path(save_name)
	
	if not ResourceLoader.exists(path):
		Err.err("No save info found at \"%s\"" % path)
		return null
		
	var save_info_to_load:SaveInfoData = ResourceLoader.load(path, "", ResourceLoader.CacheMode.CACHE_MODE_IGNORE_DEEP)
	return save_info_to_load
	
static func load_from_file(save_name:String, apply:bool=true) -> SaveData:
	var path:String = get_save_path(save_name)
	
	if not ResourceLoader.exists(path):
		Err.err("No save found at \"%s\"" % path)
		return null
	var save_to_load:SaveData = ResourceLoader.load(path, "", ResourceLoader.CacheMode.CACHE_MODE_IGNORE_DEEP)
	if apply:
		load_from_save(save_to_load)
	return save_to_load
	
