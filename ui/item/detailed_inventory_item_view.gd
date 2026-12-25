extends InventoryItemView

class_name DetailedInventoryItemView

func update_info():
	super()
	if not is_node_ready():
		return
	
	if item:
		%description.text = item.description
		
		var use_string:String = """%s 
%s""" % [item.pretty_item_category, "Overworld Usable" if item.world_usable else ""]
		%use_info.text = use_string
		
		var ranged_weapon := item as RangedWeaponItem
		if ranged_weapon:
			var ammo_str:String = ranged_weapon.get_ammunition_details()
			%ammunition_info.text = ammo_str
			%ammunition_info.visible = true
		else:
			%ammunition_info.visible = false
		
		
		%details.visible = true
	else:
		%details.visible = false


func _on_item_inventory_only_changed(old_item_inventory_only: Item) -> void:
	if old_item_inventory_only != item_inventory_only:
		update_info()
