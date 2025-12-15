extends Node2D

const BULLET_SCENE: PackedScene = preload("res://scenes/bullet.tscn")
var bullet_spread : float = - PI / 20
var current_bullet_spread : Vector2
var bullet_spread_difference : float

@onready var enemies : Node2D = $Enemies

var rng = RandomNumberGenerator.new()

func _process(_delta: float) -> void:
	for child in enemies.get_children():
		child.get_node("EnemyTestStateMachine").current_state.player_position = $Player.position

func _on_player_shoot(position: Vector2, direction: Vector2, bullet_count: int) -> void:
	bullet_spread_difference = (bullet_spread * 2) / bullet_count
	current_bullet_spread = direction.rotated(bullet_spread)
	
	for bullet in range(bullet_count):
		var bullets = BULLET_SCENE.instantiate()
		$Bullets.add_child(bullets)
		bullets.position = position + Vector2(10 * direction.x + rng.randi_range(0, 10), 1)
		bullets.starting_position = bullets.position
		bullets.direction = current_bullet_spread
		current_bullet_spread = current_bullet_spread.rotated(- bullet_spread_difference + rng.randf_range(- PI / 40, PI / 40))
	
	
