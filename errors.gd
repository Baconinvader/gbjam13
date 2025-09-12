extends Node

class_name Errors

const STACK_LINES_TO_SHOW:int=4

## Print some of the stack that spawned a message
func print_trunc_stack(stack:Array[Dictionary], lines_to_show:int=-1):
	if lines_to_show == -1:
		lines_to_show = STACK_LINES_TO_SHOW
	for i in range(1,lines_to_show+1):
		if i >= stack.size():
			break
		var line:Dictionary = stack[i]
		print("\t>%s:%d (%s)" % [line["function"], line["line"], line["source"]])
			

## Used for debugging
func err(text:String, lines_to_show:int=-1):
	var prefix:String = "ERR:"
	var err_string:String = "%s %s" % [prefix, text]
	print(err_string)
	var stack:Array[Dictionary] = get_stack()
	print_trunc_stack(stack, lines_to_show)
	#print("STACK: ",get_stack())
	
func warn(text:String, lines_to_show:int=-1):
	var prefix:String = "WARN:"
	var warn_string:String = "%s %s" % [prefix, text]
	print(warn_string)
	var stack:Array[Dictionary] = get_stack()
	print_trunc_stack(stack, lines_to_show)
	
func trace(text:String, lines_to_show:int=-1):
	var prefix:String = "TRACE:"
	var trace_string:String = "%s %s" % [prefix, text]
	if g.trace_logging_enabled:
		print(trace_string)
		var stack:Array[Dictionary] = get_stack()
		print_trunc_stack(stack, lines_to_show)
	
