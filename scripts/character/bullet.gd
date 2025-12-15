extends Area2D

const BULLET_DAMAGE = 6

var direction := Vector2(0, 0)
var starting_position := Vector2(0, 0)
@export var bullet_speed : int = 600
var max_shot_distance : int = 250
var hit : bool = false

signal bullet_hit(damage: int)

func _process(delta: float) -> void:
	if !hit:
		if (starting_position - position).length() < max_shot_distance:
			position += bullet_speed * direction * delta
		else:
			self.queue_free()


func _on_body_entered(_body: Node2D) -> void:
		self.queue_free()


func _on_area_entered(area: Area2D) -> void:
	if "get_damage" in area:
		hit = true
		$Sprite2D.visible = false
		var damage_delt = BULLET_DAMAGE + randi_range(-1, 1)
		area.get_damage(damage_delt)
		bullet_hit.emit(damage_delt)
		$DespawnTimer.start()


func _on_despawn_timer_timeout() -> void:
	self.queue_free()
