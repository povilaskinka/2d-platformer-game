extends EnemyState

class_name EnemyTestAttackState

func state_process(delta):
	super.state_process(delta)
	if (enemy.position - player_position).length() > 400:
		next_state = enemy_state_machine.follow_state 
	
	enemy.velocity += (player_position - enemy.position).normalized() * 10
