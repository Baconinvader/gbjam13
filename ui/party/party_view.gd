extends Control

class_name PartyView

## If set, cannot be interacted with
var disabled:bool = false:set=_set_disabled
func _set_disabled(val:bool):
	var old_val:bool = disabled
	disabled = val
	
	for member_view:PartyMemberView in member_views:
		member_view.disabled = disabled
	
	if disabled:
		%inventory_disable_rect.visible = true
	else:
		%inventory_disable_rect.visible = false
	
signal disabled_set(old_val:bool)

var party:Party:set=_set_party
func _set_party(val:Party):
	var old_val:Party = party
	if old_val == val: return
		
	if party:
		party.members_changed.disconnect(_on_party_members_changed)
		party.inventory.selected_changed.disconnect(_on_inventory_selected_changed)
		%inventory_view.inventory = null
		
	party = val
	if party:
		party.members_changed.connect(_on_party_members_changed)
		party.inventory.selected_changed.connect(_on_inventory_selected_changed)
		%inventory_view.inventory = party.inventory
		
	update_info()
	update_inventory_can_select()
		
var member_views:Array[PartyMemberView]:get=_get_member_views
func _get_member_views() -> Array[PartyMemberView]:
	var views:Array[PartyMemberView] = []
	for child:Node in %tabs.get_children():
		var view := child as PartyMemberView
		if not view: continue
		views.append(view)
	return views
		
var selected_member_view:PartyMemberView:get=_get_selected_member_view
func _get_selected_member_view() -> PartyMemberView:
	if %tabs.current_tab == -1: return null
	var tab:Control = %tabs.get_child(%tabs.current_tab)
	var view := tab as PartyMemberView
	return view
	
var selected_gear_slot:GearSlot:get=_get_selected_gear_slot
func _get_selected_gear_slot() -> GearSlot:
	if selected_member_view.selected_gear_slot_view:
		var gear_slot:GearSlot = selected_member_view.selected_gear_slot_view.gear_slot
		return gear_slot
	return null
		
func _on_party_members_changed():
	update_info()
		
func update_info():
	for child:Node in %tabs.get_children():
		var view := child as PartyMemberView
		if not view: continue
		# To avoid name issues
		view.free()
		
	var i:int = 1
	for member:PartyMember in party.members:
		var view:PartyMemberView = load("res://ui/party/party_member_view.tscn").instantiate()
		view.party_member = member
		view.gear_slot_view_selected.connect(_on_gear_slot_view_selected)
		view.name = "M%d" % i
		%tabs.add_child(view)
		
		i += 1
		
	disabled = disabled
		
func _on_gear_slot_view_selected(view:GearSlotView):
	if view:
		var gear_slot:GearSlot = view.gear_slot
		%inventory_view.filter = [gear_slot.gear_type]
	else:
		%inventory_view.filter = []
		
	update_inventory_can_select()
	
func _on_inventory_selected_changed(_old_item:Item):
	var sel:Item = party.inventory.selected_item
	if not sel:return
	
	# Equip
	if selected_gear_slot:
		selected_gear_slot.item = sel
		
	update_inventory_can_select()
		
func update_inventory_can_select():
	for view:InventoryItemView in %inventory_view.item_views:
		var slot:GearSlot = selected_gear_slot
		if not slot:
			view.can_select = false
		else:
			view.can_select = view.item.can_equip_to_slot(slot)


	
			
