extends EnemyState

class_name EnemyTestFollowState

func state_process(delta):
	super.state_process(delta)
	if (enemy.position - player_position).length() < 100:
		next_state = enemy_state_machine.attack_state

func on_enter():
	enemy.velocity = Vector2(0, 0)
