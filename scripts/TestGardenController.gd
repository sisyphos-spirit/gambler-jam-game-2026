extends Node2D


@onready var player: PlayerController = $Player
@onready var watering_roulette: WateringRoulette = $WateringRoulette

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.interact_with_plant.connect(watering_roulette.open_for_plant)

	for plant in get_tree().get_nodes_in_group("Plants"):
		plant.ready_to_follow.connect(player.add_follower)