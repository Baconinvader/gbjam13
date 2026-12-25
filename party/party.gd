extends Node

class_name Party

## All PartyMembers, note %members is only used for temporary storage,
## don't set directly, use add/remove member
var members:Array[PartyMember] = []:set=_set_members
func _set_members(val:Array[PartyMember]):
	var old_val:Array[PartyMember] = members
	members = val
	if members != old_val:
		members_changed.emit()
	else:
		pass

## Room party members are currently in, if any
## Sync with g.level.room for now
var current_room:Room = null:get=_get_current_room,set=_set_current_room
func _get_current_room() -> Room:
	return _current_room
	
## Set through Level signal connections
var _current_room:Room = null
func _set_current_room(val:Room):
	if not g.level: return
	var old_val:Room = _current_room
	if _current_room:
		take_from_room(_current_room)
	
	if g.level and g.level.room != val:
		g.level.room = val
		
	if _current_room:
		last_room = _current_room
		_current_room.visited = true
		put_in_room(_current_room)
		
	current_room_set.emit(_current_room)
	
## Last Room visited (non-null version of Room)
var last_room:Room = null

## Emitted when current_room is set
signal current_room_set(old_room:Room)

## Which Room we are overtop of in the overworld
var world_room:Room:set=_set_world_room
func _set_world_room(val:Room):
	var old_val:Room = world_room
	world_room = val
	if old_val != world_room:
		last_world_room = old_val
		if world_room.move_to_sound_name:
			Sound.play(world_room.move_to_sound_name)
		
	if world_room:
		world_room.uncovered = true
	world_room_set.emit(old_val)
	
signal world_room_set(old_room:Room)

## The Room we were overtop of before the current room
var last_world_room:Room = null

## Shared Inventory for this Party
@onready var inventory:Inventory = %inventory

## Add new PartyMember
func add_member(member:PartyMember):
	if member in members:
		Err.warn("%s already in Party" % member)
		return
	
	members.append(member)
	member.party = self
	if member.get_parent():
		member.get_parent().remove_child(member)
	%members.add_child(member)
	members_changed.emit()
	
## Remove PartyMember
func remove_member(member:PartyMember):
	if not member in members:
		Err.warn("%s not in Party" % member)
		return
		
	members.erase(member)
	member.party = null
	if member.get_parent() == %members:
		%members.remove_child(member)
	members_changed.emit()
		
## Emitted whenever members added/removed/set
signal members_changed()

## Take all members from a given Room and return them to this Node
func take_from_room(room:Room):
	for ent:Entity in room.entities:
		if not ent in members:
			continue
		room.entities_node.remove_child(ent)
		%members.add_child(ent)
		
## Take from current Room
func take():
	if not current_room:
		Err.warn("Party take method called without room being set")
		return
	take_from_room(current_room)
	current_room = null
		
## Add all members to a Room,
## use the current_room setter instead of this directly
func put_in_room(room:Room):
	for member:PartyMember in members:
		if member.get_parent() != %members:
			Err.warn("%s expected to be child of Party members node, but had parent %s" % [member, member.get_parent()])
		if member.get_parent():
			member.remove_child(member)
			
		room.add_entity(member)
		
## Get Orders when no Stage, called by OrderManager
func get_base_orders() -> Array[Order]:
	var order_list:Array[Order] = []
	return order_list
		
## Make a Move/Teleport order for a given Room
func make_connection_order(con_room:Room, from_room:Room) -> Order:
	
	var dir:Vector2i = from_room.connections.find_key(con_room)
	var con_type:Room.ConnectionType = from_room.connection_types.get(dir, Room.ConnectionType.MOVE)
	match con_type:
		Room.ConnectionType.MOVE:
	
			var move_order:MoveOrder = Order.mo("move", {"dir":dir})
			return move_order
			
		Room.ConnectionType.TELEPORT:
			var teleport_order:TeleportOrder = Order.mo("teleport", {"room":con_room})
			return teleport_order
			
	Err.err("Unable to create connection order for %s -> %s" % [from_room, con_room])
	return null
		
func _ready():
	
	#inventory.try_add_item_data("test_item", 1)
	#inventory.try_add_item_data("test_item2", 3)
	#inventory.try_add_item_data("test_item3", 5)
	
	inventory.try_add_item_data("survival_knife_item", 1)
	inventory.try_add_item_data("axe_item", 1)
	inventory.try_add_item_data("handgun_item", 1)
	#inventory.try_add_item_data("assault_rifle_item", 1)
	
	inventory.try_add_item_data("basic_winter_coat_item", 1)
	inventory.try_add_item_data("basic_winter_hat_item", 1)
	
	inventory.try_add_item_data("medkit_item", 1)
	
	#inventory.try_add_item_data("lab_elevator_keycard_item", 2)
	
	inventory.try_add_item_data("blowtorch_item", 2)
	inventory.try_add_item_data("flare_item", 2)
	inventory.try_add_item_data("grenade_item", 2)
	
	g.level_reset.connect(_on_level_reset)
	
func _on_level_reset(old_level:Level):
	if old_level != g.level:
		if old_level:
			old_level.room_set.disconnect(_on_level_room_set)
		if g.level:
			g.level.room_set.connect(_on_level_room_set)
		
	_on_level_room_set(null)
	
	g.level.room = null
	
func _on_level_room_set(old_room:Room):
	_current_room = g.level.room
	if g.level.room:
		world_room = g.level.room
	elif old_room:
		world_room = old_room
		
# Setup/reset party members
func setup_members():
	var old_members:Array[PartyMember] = members.duplicate()
	for member:PartyMember in old_members:
		remove_member(member)
		member.free()
		
	# Setup Party Members
	var pm_data_list:Array[Dictionary] = [
	{
		"entity_name":"Tomas"
	},
	{
		"entity_name":"Connor"
	},
	{
		"entity_name":"Ronald"
	}
	]
	
	for pm_data:Dictionary[String,Variant] in pm_data_list:
		var pm:PartyMember = load("res://ent/creature/party/party_member.tscn").instantiate()
		for prop_name:String in pm_data:
			var prop_val = pm_data[prop_name]
			pm.set(prop_name, prop_val)
		add_member(pm)
	
	
