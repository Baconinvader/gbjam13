extends Item

class_name WeaponItem

## Damage done to targets
@export var base_damage:float = 1.0

@export var damage_type:g.DamageType = g.DamageType.BLUNT


func get_use_priority(user:Entity) -> float:
	if super(user) < 0.0: return -1.0
	if not user.room: return -1.0
	
	# Assume party member cus idgaf
	var party_member := user as PartyMember
	var enemies:Array[Enemy] = party_member.room.enemies
	if not enemies:
		return -1.0
		
	return 1.0

## Base damage that wil be done to the specified target,
## before applying defense, etc.
## Override as required
func get_base_damage(_target:Entity) -> float:
	return base_damage
	
	
func on_use(user:Entity, stage:Stage):
	var party_member := user as PartyMember
	
	
	var target:Creature = party_member.pick_attack_target()
	if target:
		party_member.attack_item = self
		
	var attack_stages:Array[Stage] = add_attack_stages(party_member, target, stage)
	for attack_stage:Stage in attack_stages:
		stage.queue_child_stage(attack_stage)
		
## Create the actual Attack etc stages for this WeaponItem
func add_attack_stages(user:PartyMember, target:Creature, stage:Stage) -> Array[Stage]:
	var stages:Array[Stage] = []
	
	# For e.g. GrenadeItem
	var allow_null:bool = true if consume_amount else false
	var ns:Stage = Stage.ms("attack_stage", {"attacker":user, "target":target
	, "effect_name": effect_frames_name
	, "allow_null_obj":allow_null, "obj":self})# Set obj explicitly as may be done via ChoiceStage
	
	stages.append(ns)
	return stages
	
	
	
