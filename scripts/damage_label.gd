extends Label

func _on_bullet_bullet_hit(damage: int) -> void:
	var tween = create_tween()
	tween.tween_property(self, "position", Vector2(position.x, position.y - 15), 0.6)
	text = str(damage)
