extends Control

class_name StatsView

## Can either be an Item or a Combatant
@export var obj:Node:set=_set_obj
func _set_obj(val:Node):
	obj = val
	update_info()
	
@export var defence_types_to_show:Array[g.DamageType] = [
	g.DamageType.BLUNT,
	g.DamageType.SHARP,
	g.DamageType.ENERGY,
	g.DamageType.FIRE,
	g.DamageType.COLD
]

const defence_TYPE_ICONS:Dictionary[g.DamageType, Texture2D] = {
	g.DamageType.BLUNT:preload("res://res/gfx/ui/icons/defence_icon_blunt.tres"),
	g.DamageType.SHARP:preload("res://res/gfx/ui/icons/defence_icon_sharp.tres"),
	g.DamageType.ENERGY:preload("res://res/gfx/ui/icons/defence_icon_energy.tres"),
	g.DamageType.FIRE:preload("res://res/gfx/ui/icons/defence_icon_fire.tres"),
	g.DamageType.COLD:preload("res://res/gfx/ui/icons/defence_icon_cold.tres"),
	
}

var item:Item:
	get: return obj as Item
var combatant:Combatant:
	get: return obj as Combatant
	
	
func update_info():
	if not obj:
		%stats_list.clear()
		return
		
	%stats_list.clear()
	
	# Show damage
	if combatant:
		var val_str:String
		var icon:Texture2D = preload("res://res/gfx/ui/icons/damage_icon.tres")
		if combatant is PartyMember:
			var dmg1:float = 0.0
			var dmg2:float = 0.0
			if combatant.weapon_primary: dmg1 = combatant.get_base_damage_for_weapon(combatant.weapon_primary, null)
			if combatant.weapon_secondary: dmg2 = combatant.get_base_damage_for_weapon(combatant.weapon_secondary, null)
			val_str = "DMG: %s / %s" % [dmg1, dmg2]
		else:
			val_str = "DMG: %s" % combatant.base_damage
			
		%stats_list.add_item(val_str, icon, false)
	
	# Show defence
	if (item is ArmourItem) or combatant:
		for type:g.DamageType in defence_types_to_show:
			var icon:Texture2D = defence_TYPE_ICONS[type]
			var type_name:String = g.DamageType.find_key(type).to_lower()
			
			var val:float = 0.0
			if item:
				var armour := item as ArmourItem
				val = armour.get_defence(type)
				
			elif combatant:
				val = -combatant.calculate_defence_from_damage(0.0, type)
				
			var val_str:String = "DEF [%s]: %s" % [type_name, val]
				
			%stats_list.add_item(val_str, icon, false)
		
		
	
