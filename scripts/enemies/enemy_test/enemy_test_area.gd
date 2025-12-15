extends Area2D

@onready var healthbar = $HealthBar

const MAX_HEALTH = 100
var health : int = 0

var damage = 10

var knockback_strength : float = 200
var knockback_direction := Vector2(0, 0)
var knockback_duration : float = 0.12

func _ready() -> void:
	health = MAX_HEALTH
	healthbar.init_health(health)


func _physics_process(_delta: float) -> void:
	check_death()

func get_damage(damage_taken: int):
	var tween = create_tween()
	tween.tween_property($Sprite2D, "material:shader_parameter/amount", 1.0, 0.0)
	tween.tween_property($Sprite2D, "material:shader_parameter/amount", 0.0, 0.1).set_delay(0.15)
	health -= damage_taken
	
	healthbar.health = health

func check_death():
	if health <= 0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if "get_damage" in body and body.character_state_machine.current_state != body.character_state_machine.dash_state:
		knockback_direction = (body.global_position - global_position).normalized()
		body.apply_knockback(knockback_direction, knockback_strength, knockback_duration)
		body.get_damage(damage)
