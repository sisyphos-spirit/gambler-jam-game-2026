class_name PlayerController extends CharacterBody2D

# Eventos
signal interact_with_plant(plant: Plant)
signal ammo_changed(ammo: int)

# Referencias de escena
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var interaction_zone: Area2D = $InteractionZone

# Variables generales
@export var speed: float = 130
var last_direction: String = "down"
var nearby_plant: Plant = null

var position_trail: Array[Vector2]
var followers: Array[PhantomPlant]
@export var trail_step: float = 4.0
@export var follower_spacing: int = 6

var max_ammo: int = 6
var current_ammo: int = 1

func _ready() -> void:
	interaction_zone.body_entered.connect(_on_interaction_zone_body_entered)
	interaction_zone.body_exited.connect(_on_interaction_zone_body_exited)
	

	position_trail.append(global_position)


func _physics_process(_delta: float) -> void:
	#Movimiento
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	
	move_and_slide()
	update_animation(direction)

	# Migas de pan
	if global_position.distance_to(position_trail[0]) > trail_step:
		position_trail.push_front(global_position)
		while position_trail.size() > (followers.size() + 2) * follower_spacing:
			position_trail.pop_back()

	# Interacción con las plantas
	if Input.is_action_just_pressed("interact") and nearby_plant != null:
		if nearby_plant.state == Plant.PlantState.ALIVE:
			if current_ammo > 0:
				interact_with_plant.emit(nearby_plant)
			else:
				# Poner algo que indique que no hay balas
				print("Sin balas")
		elif nearby_plant.state == Plant.PlantState.DEAD:
			var phantom := nearby_plant.harvest_soul()

			followers.append(phantom)
			phantom.setup(nearby_plant.plant_data.sprite_frames, self, followers.size())

func update_animation(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		animated_sprite_2d.play("idle_" + last_direction)
	else:
		if direction.x > 0:
			last_direction = "right"
		elif direction.x < 0:
			last_direction = "left"
		if direction.y > 0:
			last_direction = "down"
		elif direction.y < 0:
			last_direction = "up"
		animated_sprite_2d.play("walk_" + last_direction)

func _on_interaction_zone_body_entered(body: Node2D) -> void:
	if body is Plant and body.can_interact():
		if nearby_plant != null:
			nearby_plant.change_icon_visibility(false)

		nearby_plant = body
		nearby_plant.change_icon_visibility(true)

func _on_interaction_zone_body_exited(body: Node2D) -> void:
	if body == nearby_plant:
		nearby_plant.change_icon_visibility(false)
		nearby_plant = null

func get_trail_position(slot_index: int) -> Vector2:
	return position_trail[mini(slot_index * follower_spacing, position_trail.size() - 1)]

func teleport_to(dest: Vector2) -> void:
	global_position = dest
	position_trail.clear()
	position_trail.append(global_position)
	for plant in followers:
		plant.global_position = dest

func deliver_flowers() -> Array[PhantomPlant]:
	var delivered_flowers: Array[PhantomPlant] = followers.duplicate()
	followers.clear()
	return delivered_flowers

func consume_ammo() -> void:
	current_ammo -= 1
	if current_ammo < 0:
		current_ammo = 0
	ammo_changed.emit(current_ammo)

func recharge_ammo() -> void:
	current_ammo = max_ammo
	ammo_changed.emit(current_ammo)