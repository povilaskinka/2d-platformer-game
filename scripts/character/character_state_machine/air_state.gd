extends State

class_name AirState

const COYOTE_TIME = 0.18

@export var landing_state : State
@export var dash_state : State
@export var air_state : State
@export var double_jump_velocity : float = -350
@export var wall_jump_velocity : float = -350
@export var double_jump_animation : String = "double_jump"
@export var landing_animation : String = "landing"
@export_range(0, 1) var decelerate_on_jump_release = 0.5

var has_double_jumped : bool = false
var coyote_timer : float = 0
var can_coyote_jump : bool = false
var coyote_jump_velocity = -360

func on_enter():
	if previous_state == character_state_machine.ground_state and character.velocity.y >= 0:
		can_coyote_jump = true
	coyote_timer = COYOTE_TIME

func state_process(delta):
	super.state_process(delta)
	
	if can_coyote_jump:
		if coyote_timer > 0:
			coyote_timer -= delta
		else:
			can_coyote_jump = false
	
	momentum_direction_change = false
	
	if(character.is_on_floor()):
		next_state = landing_state

func state_input(event : InputEvent):
	if event.is_action_released("jump") && character.velocity.y < 0:
		character.velocity.y *= decelerate_on_jump_release
	
	if event.is_action_pressed("jump") and can_coyote_jump:
		jump()
	elif event.is_action_pressed("jump") && character.is_on_wall_only():
		wall_jump()
	elif event.is_action_pressed("jump") && !has_double_jumped:
		double_jump()
	

func on_exit():
	if(next_state == landing_state):
		playback.travel(landing_animation)
		has_double_jumped = false

func double_jump():
	character.velocity.y = double_jump_velocity
	playback.travel(double_jump_animation)
	has_double_jumped = true

func wall_jump():
	character.velocity.y = wall_jump_velocity
	momentum_direction_change = true
	playback.travel(double_jump_animation)

func jump():
	character.velocity.y = coyote_jump_velocity
	playback.travel(double_jump_animation)
