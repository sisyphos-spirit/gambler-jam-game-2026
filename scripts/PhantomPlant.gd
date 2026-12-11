class_name PhantomPlant extends Node2D

enum PhantomPlantState {RISING, FOLLOWING, SETTLED}

# Referencias de escena
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

# Variables globales
var leader: PlayerController
var follow_slot: int
@export var follow_speed: float = 135.0
var current_state: PhantomPlantState

func setup(frames: SpriteFrames, new_leader: PlayerController, slot: int) -> void:
	# Asigna las variables
	leader = new_leader
	follow_slot = slot
	animated_sprite.sprite_frames = frames

	# Se levanta y pasa a modo seguidor
	current_state = PhantomPlantState.RISING
	animated_sprite.play("phantom_rising")
	await animated_sprite.animation_finished
	if current_state == PhantomPlantState.RISING:
		current_state = PhantomPlantState.FOLLOWING

func _physics_process(delta: float) -> void:
	if current_state != PhantomPlantState.FOLLOWING or leader == null: return
	
	# Lógica de seguimiento
	var target_position: Vector2 = leader.get_trail_position(follow_slot)
	if global_position.distance_to(target_position) > 1.5:
		global_position = global_position.move_toward(target_position, follow_speed * delta)
		animated_sprite.play("phantom_walk")
	else:
		animated_sprite.pause()

func settle(target_pos: Vector2) -> void:
	# Se asienta en su posición
	current_state = PhantomPlantState.SETTLED
	leader = null
	global_position = target_pos
	animated_sprite.play("phantom_idle")