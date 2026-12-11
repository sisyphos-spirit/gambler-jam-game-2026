class_name PhantomPlant extends Node2D

enum PhantomPlantState {RISING, FOLLOWING, WAITING, WALKING_TO_SLOT, SETTLED}

# Eventos
signal arrived_at_slot()

# Referencias de escena
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

# Variables globales
var leader: PlayerController
var follow_slot: int
@export var follow_speed: float = 135.0
var current_state: PhantomPlantState
var settle_target: Vector2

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
	match current_state:
		PhantomPlantState.FOLLOWING:
			if leader == null: return

			var target_position: Vector2 = leader.get_trail_position(follow_slot)
			if global_position.distance_to(target_position) > 1.5:
				global_position = global_position.move_toward(target_position, follow_speed * delta)
				animated_sprite.play("phantom_walk")
			else:
				animated_sprite.pause()

		PhantomPlantState.WALKING_TO_SLOT:
			if global_position.distance_to(settle_target) > 1.5:
				global_position = global_position.move_toward(settle_target, follow_speed * delta)
				animated_sprite.play("phantom_walk")
			else:
				global_position = settle_target
				current_state = PhantomPlantState.SETTLED
				animated_sprite.play("phantom_idle")

				arrived_at_slot.emit()

func settle(target_pos: Vector2) -> void:
	wait_for_delivery()
	walk_to_slot(target_pos)


func wait_for_delivery() -> void:
	leader = null
	current_state = PhantomPlantState.WAITING
	animated_sprite.play("phantom_idle")

func walk_to_slot(target_pos: Vector2) -> void:
	settle_target = target_pos
	current_state = PhantomPlantState.WALKING_TO_SLOT