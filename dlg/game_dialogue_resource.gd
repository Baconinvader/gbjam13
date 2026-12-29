extends DialogueResource

class_name GameDialogueResource

## If set, stage_manager.progress() called automatically when line ends
var progress_on_line_finish:bool = false

## If set, when this resource ends stage_manager.progress() called
var progress_on_finish:bool = false

## Create from standard DialogueResource
static func create_from_res(res:DialogueResource) -> GameDialogueResource:
	var new_game_res:GameDialogueResource = GameDialogueResource.new()
	
	new_game_res.using_states = res.using_states
	new_game_res.titles = res.titles
	new_game_res.first_title = res.first_title
	new_game_res.character_names = res.character_names
	new_game_res.lines = res.lines
	new_game_res.raw_text = res.raw_text
	
	new_game_res.progress_on_finish = false
	new_game_res.progress_on_finish = false
	
	return new_game_res
	
