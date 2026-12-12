extends Node2D

# Referencias de escena
@onready var player: PlayerController = $Player
@onready var watering_roulette: WateringRoulette = $WateringRoulette
@onready var drop_zone: Area2D = $DropZone
@onready var portal_h: Area2D = $Portal_H
@onready var portal_u: Area2D = $Portal_U
@onready var spawn_h: Marker2D = $Spawn_H
@onready var spawn_u: Marker2D = $Spawn_U
@onready var deliver_slots: Node2D = $DeliverSlots
@onready var fuente: Area2D = $Fuente/InteractionZone

# Variables globales
var planted_count: int = 0


func _ready() -> void:
	player.interact_with_plant.connect(watering_roulette.open_for_plant)

	watering_roulette.spin_the_wheel.connect(player.consume_ammo)
	player.ammo_changed.connect(watering_roulette._on_ammo_changed)
	fuente.body_entered.connect(_on_fuente_body_entered)

	portal_h.body_entered.connect(_on_portal_h_body_entered)
	portal_u.body_entered.connect(_on_portal_u_body_entered)
	drop_zone.body_entered.connect(_on_drop_zone_body_entered)
	
func _on_drop_zone_body_entered(body: Node2D) -> void:
	if body == player and !player.followers.is_empty():
		var flowers_delivered: Array[PhantomPlant] = player.deliver_flowers()
		var slots := deliver_slots.get_children()
		var flower_positions: Array[Vector2]
		
		for phantom in flowers_delivered:
			phantom.wait_for_delivery()
			if planted_count < slots.size():
				flower_positions.append(slots[planted_count].global_position)
			else:
				# Jardín desbordado Cranked to 11!
				flower_positions.append(deliver_slots.global_position + Vector2(randf_range(-40, 40), randf_range(-40, 40)))
			planted_count += 1

		for phantom in flowers_delivered:
			phantom.walk_to_slot(flower_positions[0])
			flower_positions.remove_at(0)
			await phantom.arrived_at_slot

func _on_portal_h_body_entered(body: Node2D) -> void:
	if body == player:
		player.teleport_to(spawn_u.global_position)

func _on_portal_u_body_entered(body: Node2D) -> void:
	if body == player:
		player.teleport_to(spawn_h.global_position)

func _on_fuente_body_entered(body: Node2D) -> void:
	if body == player:
		player.recharge_ammo()
