extends Creature

class_name PartyMember

## Set through Party
var party:Party
var party_index:int:
	get: return party.members.find(self) if party else -1

@onready var gear_slots_node:Node = %gear_slots

var gear_slots:Array[GearSlot]:get=_get_gear_slots
func _get_gear_slots() -> Array[GearSlot]:
	var slots:Array[GearSlot] = []
	for node:Node in %gear_slots.get_children():
		var gs := node as GearSlot
		if not gs:continue
		slots.append(gs)
	return slots
	
var gear:Array[Item]:get=_get_gear
func _get_gear() -> Array[Item]:
	var gear_items:Array[Item] = []
	for gs:GearSlot in gear_slots:
		if not gs.item: continue
		gear_items.append(gs.item)
	return gear_items
	
## Emitted whenever any GearSlots have their contents changed
signal gear_changed(slot:GearSlot)
	
## If not set, actions happen automatically in combat
@export var manual_combat_control:bool = true
	
var weapon_primary:WeaponItem:
	get:
		var item:Item = %tool_primary_gear_slot.item
		return item as WeaponItem

var weapon_secondary:WeaponItem:
	get:
		var item:Item = %tool_secondary_gear_slot.item
		return item as WeaponItem

## Get base damage reduction for a given type
func get_defense_for_type(type:g.DamageType) -> float:
	var def_sum:float = base_defense
	for item:Item in gear:
		var armour := item as ArmourItem
		if not armour:continue
		
		var def:float = armour.get_defense(type)
		def_sum += def
	return def_sum
			
func calculate_defense_from_damage(amount:float, type:g.DamageType, source:Object=null) -> float:
	return minf(get_defense_for_type(type), amount)
	

	
## Get the base damage for a given weapon with any modifiers added
func get_base_damage_for_weapon(weapon:WeaponItem, target:Entity) -> float:
	var dmg_sum:float = weapon.get_base_damage(target)
	return dmg_sum
	

## Set this in get_stages so it's state can be used
var attack_item:WeaponItem
func calculate_damage_to(target:Entity) -> float:
	if not attack_item:
		Err.err("%s tried to calculate damage with null attack_item" % self)
		return 0.0
		
	var type:g.DamageType = attack_item.damage_type
	var dmg:float = get_base_damage_for_weapon(attack_item, target)
	var def:float = target.calculate_defense_from_damage(dmg, type, self)
	return dmg-def

## Make sure to actually set the correct values from this in get_stages()
func pick_attack_item() -> WeaponItem:
	var item:WeaponItem = null
	if weapon_primary:
		item = weapon_primary
	elif weapon_secondary:
		item = weapon_secondary
	else:
		item = null
	return item
		
## Pick item to set attack_item to
func pick_attack_target() -> Creature:
	var enemies:Array[Enemy] = room.enemies
	if not enemies: return null
	return enemies.pick_random()
	
func get_stages() -> Array[Stage]:
	var stages:Array[Stage] = super()
	
	var stage_names:Array[String] = []
	var stage_kwargs:Array[Dictionary] = []
	
	# Used for manual selection, each key is index into stage_names
	var choice_pretty_names:Dictionary[int, String] = {}
	
	# See if there are any Items we can use, and priority
	var usable_items:Dictionary[Item, float] = {}
	var temperature_items:Array[Item] = []
	for item:Item in gear:
		if item.can_use(self):
			var priority:float = item.get_use_priority(self)
			if priority >= 0.0:
				usable_items[item] = priority
				
		
	if usable_items:
		var use_item:Item = null
		var i:int = 0
		for item:Item in usable_items:
			if manual_combat_control:
				use_item = item
			else:
				var priority:float = usable_items[item]
				if not use_item or usable_items[use_item] < priority:
					use_item = item
		
			if manual_combat_control or i == usable_items.size()-1:
				stage_names.append("use_item_stage")
				stage_kwargs.append( {"item":use_item})
				if manual_combat_control:
					choice_pretty_names[stage_names.size()-1] = "Use %s" % use_item.pretty_name
			i += 1
	else:
		var enemies:Array[Enemy] = room.enemies
		if enemies:
			#var weakest_enemy:Enemy = enemies[0]
			#for enemy:Enemy in enemies:
			#	if enemy.max_health < weakest_enemy:
			#		weakest_enemy
			var target:Creature = pick_attack_target()
			
			stage_names.append("struggle_attack")
			stage_kwargs.append({"attacker":self, "target":target, "amount":base_damage})
			if manual_combat_control:
				choice_pretty_names[stage_names.size()-1] = "Struggle against %s" % target.pretty_name

		
	if manual_combat_control:
		var choice_data:Dictionary[String, Dictionary] = {}
		
		for i:int in stage_names.size():
			var stage_name:String = stage_names[i]
			# Since we need unique names
			while stage_name in choice_data:
				stage_name = "dummy_%s" % stage_name
				stage_names[i] = stage_name
			
			var kwargs:Dictionary = stage_kwargs[i] #as Dictionary[String, Dictionary]
			
			choice_data[stage_name] = kwargs
		
		if stage_names:
			if stage_names.size() > 1:
				var choices_stage:ChoicesStage = Stage.ms("choices", {"choices":stage_names.duplicate(),
				"header_text":"Choose Option For %s" % entity_name,
				 "pretty_choices":choice_pretty_names, "choices_data":choice_data})
				choices_stage.choice_selected.connect(_on_choices_stage_choice_selected, CONNECT_ONE_SHOT)
				stages.append(choices_stage)
			else:
				# Only one choice
				for i:int in stage_names.size():
					var stage_name:String = stage_names[i]
					var kwargs:Dictionary[String, Variant] = {}
					for k:String in stage_kwargs[i]: kwargs[k] = stage_kwargs[i][k]
						
					var ns:Stage = Stage.ms(stage_name, kwargs)
					
					stages.append(ns)
		
	else:	
		for i:int in stage_names.size():
			var stage_name:String = stage_names[i]
			var kwargs:Dictionary[String, Variant] = stage_kwargs[i] as Dictionary[String, Variant]
			var ns:Stage = Stage.ms(stage_name, kwargs)
			
			stages.append(ns)
			
	return stages

func _on_choices_stage_choice_selected(stage:ChoicesStage, choice:String, data:Variant):
	var kwargs:Dictionary[String,Variant] = {}
	for k:String in data:
		var v:Variant = data[k]
		kwargs[k] = v
		
	# Need to remove stuff added for unique names
	choice = choice.replace("dummy_", "")
	var result_stage:Stage = stage.mcs(choice, kwargs)
	result_stage.obj = self

func _ready() -> void:
	for gear:GearSlot in gear_slots:
		gear.item_set.connect(_on_gear_slot_item_set)
		
		
func _on_gear_slot_item_set(slot:GearSlot):
	gear_changed.emit(slot)
	
func die(cause:Object=null):
	super(cause)
	
	health = 0.0
	die_queued = false
	var alive_members:bool = false
	for member:PartyMember in party.members:
		if member.health > 0:
			alive_members = true
			break
			
	if not alive_members:
		g.game_over.emit()

func update_stages():
	super()
	for item:Item in gear:
		item.update_stages()
