extends Node

class_name Combatant

@export var combatant_name:String = "Combatant"

@export var max_health:float = 8.0
var health:float = max_health:set=_set_health
func _set_health(val:float):
	health = val
	if health <= 0.0:
		die()

## Added to damage
@export var base_damage:float = 1.0
var damage:float:get=_get_damage
func _get_damage() -> float:
	return base_damage
	
## Subtracted from damage
@export var base_defence:float = 0.0
var defence:float:get=_get_base_defence
func _get_base_defence() -> float:
	return base_defence
	
@export var side:String = "Enemy"
	
## Since we reparent the Combatant for battles, we have to move it back after
var old_owner:Node = null
func _ready() -> void:
	if old_owner:
		Err.warn("Combatant %s already had old_owner: %s" % [self, old_owner])
	old_owner = get_parent()
	
func die():
	info_updated.emit()
	died.emit(self)
signal died(combatant:Combatant)

func change_health(amount:float):
	info_updated.emit()
	health += amount

## Do damage to this Combatant
## Damage should be precalculated
func do_damage(amount:float):
	amount = maxf(0.0, amount-defence)
	change_health(-amount)
	
func start_turn():
	turn_started.emit(self)
	info_updated.emit()
	do_turn()
	
## Called when the BattleManager this Combatant is added to starts
## Override as required.
## NOT called via signal
func _on_battle_started():
	pass
	
## Do anything required for this Combatant's turn
## Override as required but made sure to emit turn_ended
func do_turn():
	info_updated.emit()
	turn_ended.emit(self)

signal turn_started(combatant:Combatant)
signal turn_ended(combatant:Combatant)

## Emitted when any info changes about the Combatant changes, used by CombatantView
signal info_updated()
