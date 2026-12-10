class_name PlayerController extends CharacterBody2D

# Eventos
signal interact_with_plant(plant: Plant)

# Referencias de escena
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var interaction_zone: Area2D = $InteractionZone

# Variables generales
@export var speed: float = 130
var last_direction: String = "down"
var nearby_plant: Plant = null

func _ready() -> void:
	interaction_zone.body_entered.connect(_on_interaction_zone_body_entered)
	interaction_zone.body_exited.connect(_on_interaction_zone_body_exited)


func _physics_process(_delta: float) -> void:
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	
	move_and_slide()
	update_animation(direction)

	if Input.is_action_just_pressed("interact") and nearby_plant != null:
		interact_with_plant.emit(nearby_plant)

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
	if body is Plant and !body.is_dead:
		if nearby_plant != null:
			nearby_plant.change_icon_visibility(false)

		nearby_plant = body
		nearby_plant.change_icon_visibility(true)

func _on_interaction_zone_body_exited(body: Node2D) -> void:
	if body == nearby_plant:
		nearby_plant.change_icon_visibility(false)
		nearby_plant = null
