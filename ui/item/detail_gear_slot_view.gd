extends GearSlotView

class_name DetailGearSlotName

func _on_gear_slot_item_set(old_item:Item):
	if old_item:
		old_item.use_time_left_set.disconnect(_on_item_use_time_left_set)
	super(old_item)
	if gear_slot.item:
		gear_slot.item.use_time_left_set.connect(_on_item_use_time_left_set)

func update_info():
	super()
	if not gear_slot:
		%clear_button.visible = false
		%use_button.visible = false
		%gear_type.visible = false
		%details.visible = false
		%description.visible = false
		return
		
	var gt:String = str(GearSlot.GearType.find_key(gear_slot.gear_type) ).capitalize()
	%details.visible = true
	%gear_type.text = gt
	%gear_type.visible = true
		
	var gsi:Item = gear_slot.item
	if gsi:
		%details.visible = true
		%clear_button.visible = true
		if gsi:
			%use_button.visible = true
		else:
			%use_button.visible = false
			
		%description.visible = true
		%description.text = gsi.description
	else:
		%details.visible = false
		%clear_button.visible = false
		%use_button.visible = false
		%description.visible = false
		return
		
	if %use_button.visible:
		%use_button.text = "Use\n%s" % gsi.pretty_name
		if gsi.can_use(gear_slot.owner):
			%use_button.disabled = false
		else:
			%use_button.disabled = true
			
		
			
	var ranged_weapon := gsi as RangedWeaponItem if gear_slot else null
	if ranged_weapon:
		var ammo_str:String = ranged_weapon.get_ammunition_details()
		%ammunition_info.text = ammo_str
		%ammunition_info.visible = true
	else:
		%ammunition_info.visible = false
		
	if not is_zero_approx(gsi.temperature):
		
		%temperature_info.text = "Temp: %.1f°C" % (gsi.temperature * 5.0)
		%temperature_info.visible = true
	else:
		%temperature_info.visible = false
		
	if gsi.use_time:
		
		%time_info.text = "Time Left: "
		if gsi.use_time_left:
			%time_info.text += "%d/%d" % [gsi.use_time_left, gsi.use_time]
		else:
			%time_info.text += "%d/%d" % [gsi.use_time, gsi.use_time]
			
		%time_info.visible = true
	else:
		%time_info.visible = false

func _on_clear_button_pressed() -> void:
	gear_slot.item = null
	update_info()

func _on_use_button_pressed() -> void:
	Stage.qs(gear_slot.owner, "use_item", {"item":gear_slot.item}, true)
	update_info()
	#gear_slot.item.use(gear_slot.owner, null)

func _on_item_use_time_left_set(_old_val:int):
	update_info()
