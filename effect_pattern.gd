extends Node

class_name EffectPattern

## Actual pattern
@export var pattern:Array[Array] = [
	[0,0,1,0,0],
	[0,2,2,2,0],
	[1,2,3,2,1],
	[0,2,2,2,0],
	[0,0,1,0,0]
]

var width:int:get=_get_width
func _get_width() -> int:
	if not pattern:
		return 0
	return pattern[0].size()
	
var height:int:get=_get_height
func _get_height() -> int:
	if not pattern:
		return 0
	return pattern.size()

## Apply the effect to a particular area of tiled (pattern is centered)
func apply_at(tp:Vector2i):
	var tx:int
	var ty:int
	for x:int in width:
		for y:int in height:
			tx = tp.x+x-int(width*0.5)
			ty = tp.y+y-int(height*0.5)
			apply_to_tile(Vector2i(tx,ty), Vector2i(x,y))
			
## Get val at pattern indices
## Can override if desired, prefer to direct array access
func val(pi:Vector2i) -> float:
	return float(pattern[pi.y][pi.x])
			
## Apply the effect to a specific tile
## Override as required
func apply_to_tile(_tp:Vector2i, _pi:Vector2i):
	pass
		
