extends State

class_name GroundState

@export var jump_velocity : float = -550.0
@export var air_state : State
@export var dash_state : State
@export var ground_state : State
@export var jump_animation : String = "jump"



func state_input(event : InputEvent):
	if(event.is_action_pressed("jump")):
		jump()

func state_process(delta):
	super.state_process(delta)
	
	if(!character.is_on_floor()):
		next_state = air_state

func jump():
	character.velocity.y = jump_velocity
	next_state = air_state
	playback.travel(jump_animation)

func on_exit():
	next_state.previous_state = character_state_machine.ground_state
