extends State

class_name DashState


@export var dash_state : State

@export var dash_speed = 500.0
@export var dash_max_distance = 100.0
@export var dash_curve : Curve
@export var dash_cooldown = 1.0

var is_dashing = false
var dash_start_position = 0
var dash_direction = 0
var dash_timer = 0

func on_enter():
	# Dash activation
	if(character.direction.x && !is_dashing && dash_timer <= 0):
		is_dashing = true
		dash_start_position = character.position.x
		dash_direction = character.direction.x
		dash_timer = dash_cooldown

func state_process(delta: float) -> void:
	super.state_process(delta)
	
	# Performs the dash
	if(is_dashing):
		var current_distance = abs(character.position.x - dash_start_position)
		if(current_distance >= dash_max_distance or character.is_on_wall()):
			is_dashing = false
		else:
			character.velocity.x = dash_direction * dash_speed
			character.velocity.y = 0
		
		momentum_change.x = 9 * dash_direction
		
		#dash_curve.sample(current_distance / dash_max_distance)
	else:
		next_state = previous_state
		previous_state = null

# Improve for performance later
func _physics_process(delta: float) -> void:
	# Reduces dash timer
	if(dash_timer > 0):
		dash_timer -= delta
