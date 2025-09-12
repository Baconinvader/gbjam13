extends Node

### Store actual values in globals for consolidation

const SETTINGS_PATH:String = "user://settings.cfg"

## Sections and keys to store
const GLOBAL_KEYS:Dictionary = {
	"UI":["show_minimap", "show_input_map", "show_detailed_inventory",
		  "show_hotbar", "show_player_view"],
	"Sound":["master_vol", "music_vol", "sfx_vol"],
	"Game":["action_speed_multiplier", "use_item_on_equip", "equip_item_on_select"],
	"Misc":["force_mobile_ui"] # Move out of UI and changing device_mode causes UI settings reload
	
}

var config:ConfigFile




## Load settings from file
func load_settings():
	if not config:
		config = ConfigFile.new()
		
	var err:Error = config.load(SETTINGS_PATH)
	
	if err != OK:
		Err.warn("Failed to load user settings at \"%s\"" % SETTINGS_PATH)
		return
		
	for section:String in GLOBAL_KEYS:
		load_settings_section(section)
	
## Load settings of single section from file
func load_settings_section(section:String):
	var keys:PackedStringArray = GLOBAL_KEYS[section]
	for key:String in keys:
		var val = config.get_value(section, key)
		g.set(key, val)

## Save settings to file
func save_settings():
	if not config:
		config = ConfigFile.new()
		
	for section:String in GLOBAL_KEYS:
		save_settings_section(section)
		
	config.save(SETTINGS_PATH)
	
## Load settings of single section from file
func save_settings_section(section:String, do_save:bool=false):
	var keys:PackedStringArray = GLOBAL_KEYS[section]
	for key:String in keys:
		var val = g.get(key)
		config.set_value(section, key, val)
			
	if do_save:
		config.save(SETTINGS_PATH)
	
