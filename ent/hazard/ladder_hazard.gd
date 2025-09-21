extends Hazard

class_name LadderHazard

func apply():
	super()
	if not g.gs_flag("hazard_ladder"): Dlg.queue_text(load("res://dlg/dlg_ladder.dialogue"))
