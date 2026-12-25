extends Control

class_name PartyMemberView

## If set, cannot be interacted with
var disabled:bool = false:set=_set_disabled
func _set_disabled(val:bool):
	var old_val:bool = disabled
	disabled = val
	disabled_set.emit(old_val)
	if disabled:
		%disable_rect.visible = true
	else:
		%disable_rect.visible = false
		
	
signal disabled_set(old_val:bool)

var party_member:PartyMember:set=_set_party_member
func _set_party_member(val:PartyMember):
	if party_member:
		for view:GearSlotView in gear_slot_views:
			view.gear_slot = null
		party_member.gear_changed.disconnect(_on_party_member_gear_changed)
		party_member.temperature_changed.disconnect(_on_party_member_temperature_changed)
			
	party_member = val
	
	if party_member:
		for view:GearSlotView in gear_slot_views:
			# Set from matching name
			var slot:GearSlot = party_member.gear_slots_node.get_node(NodePath(view.name))
			view.gear_slot = slot
		party_member.gear_changed.connect(_on_party_member_gear_changed)
		party_member.temperature_changed.connect(_on_party_member_temperature_changed)
	
	update_info()


## Get all the GearSlotViews relating to the PartyMember
var gear_slot_views:Array[GearSlotView]:get=_get_gear_slot_views
func _get_gear_slot_views() -> Array[GearSlotView]:
	var views:Array[GearSlotView] = []
	for child:Node in %gear_slots.get_children():
		var gear_slot_view := child as GearSlotView
		if not gear_slot_view: continue
		views.append(gear_slot_view)
	return views
	
## The last selected GearSlotView to interact with, or null
var selected_gear_slot_view:GearSlotView:set=_set_selected_gear_slot_view
func _set_selected_gear_slot_view(val:GearSlotView):
	if selected_gear_slot_view:
		selected_gear_slot_view.is_selected = false
	selected_gear_slot_view = val
	if selected_gear_slot_view:
		selected_gear_slot_view.is_selected = true
		
	%detail_gear_slot.gear_slot = selected_gear_slot_view.gear_slot if selected_gear_slot_view else null
	gear_slot_view_selected.emit(val)
	
## Emitted when any GearSlotView clicked
signal gear_slot_view_selected(view:GearSlotView)
	
func _ready() -> void:
	%detail_gear_slot.gear_slot = null
	for view:GearSlotView in gear_slot_views:
		view.selected.connect(_on_gear_slot_view_selected)
		
func _on_gear_slot_view_selected(view:GearSlotView):
	selected_gear_slot_view = view
	
## Get a pretty external representation of party member temperature
func get_pretty_temperature(temp:float) -> String:
	var val:float = 20.0 + (temp * 5.0)
	var val_change:float = (party_member.prev_stages_temperature_change * 5.0)
	#print("PMEM: ",party_member,": ",temp," ",party_member.prev_orders_temperature," (",party_member.prev_orders_temperature_change,")")
	var s:String = "Temp: %.1f°C (%+.1f°C)" % [val, val_change]
	#print(party_member," TEMPC DISP: ",s," (",temp,", ", party_member.prev_stages_temperature_change,")")
	return s
	
func update_info():
	if not party_member:
		%party_member_name.text = ""
		
		%details.visible = false
		$exit_gear_select.visible = false
		
		return
		
	%party_member_name.text = "[%d] %s" % [g.party.members.find(party_member)+1, party_member.entity_name]
	
	%details.visible = true
	%health_bar.obj = party_member
	%temperature.text = get_pretty_temperature(party_member.temperature)
	
	var temperature_colour:Color = Color.WHITE
	if absf(party_member.temperature) >= 3.0:
		temperature_colour = Color.ORANGE_RED
	elif absf(party_member.temperature) >= 2.0:
		temperature_colour = Color.ORANGE
	elif absf(party_member.temperature) >= 1.0:
		temperature_colour = Color.YELLOW
		

		
	
	%stats.obj = party_member
	
	if selected_gear_slot_view:
		%exit_gear_select.visible = true
	else:
		%exit_gear_select.visible = false
	

func _on_exit_gear_select_pressed() -> void:
	selected_gear_slot_view = null
	
func _on_party_member_gear_changed(_gear_slot:GearSlot):
	update_info()
	
func _on_party_member_temperature_changed(_old_val):
	update_info()
