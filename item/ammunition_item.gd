extends Item

class_name AmmunitionItem

@export var ammo_type:RangedWeaponItem.AmmoType = RangedWeaponItem.AmmoType.HANDGUN

@export var restore_amount:int = 10

## Get the best RangedWeaponItem to restore using this Item, if any
func get_best_weapon(user:Entity) -> RangedWeaponItem:
	var party_member := user as PartyMember
	var weapon:RangedWeaponItem = null
	
	## Select the valid RangedWeaponItem that needs ammo the most
	var ammo_diff:int = 0
	if party_member.weapon_primary is RangedWeaponItem and party_member.weapon_primary.ammo_type == ammo_type:
		weapon = party_member.weapon_primary
		ammo_diff = party_member.weapon_primary.max_ammunition - party_member.weapon_primary.ammunition
	
	if party_member.weapon_secondary is RangedWeaponItem and party_member.weapon_secondary.ammo_type == ammo_type:
		var ammo_diff2 = party_member.weapon_primary.max_ammunition - party_member.weapon_primary.ammunition
		if ammo_diff2 > ammo_diff:
			weapon = party_member.weapon_secondary
			ammo_diff = ammo_diff2
			
	return weapon

func get_use_priority(user:Entity) -> float:
	if super(user) < 0.0: return -1.0
	
	var weapon:RangedWeaponItem = get_best_weapon(user)
	var ammo_diff:int = weapon.max_ammunition - weapon.ammunition
			
	if not weapon: return -1.0
	
	return float(ammo_diff)

		
func on_use(user:Entity, stage:Stage):
	var weapon:RangedWeaponItem = get_best_weapon(user)
	Stage.qcs(stage, self, "ammo_restore", {"item":weapon, "amount":restore_amount}, true)
	
