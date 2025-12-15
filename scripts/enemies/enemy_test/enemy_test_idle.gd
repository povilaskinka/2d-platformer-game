extends EnemyState

class_name EnemyTestIdleState

func state_process(delta):
	super.state_process(delta)
	if (enemy.position - player_position).length() < 300:
		next_state = enemy_state_machine.follow_state 
