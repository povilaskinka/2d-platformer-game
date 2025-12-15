extends State

class_name HookState

@onready var chain = get_node("../../Chain")

const CHAIN_PULL = 230

var chain_velocity := Vector2(0,0)
var unhook_distance := Vector2(10, 30)
var current_hook := Vector2(0, 0)
var current_hook_abs := Vector2(0, 0)

func state_input(event : InputEvent):
	if event.is_action_pressed("jump"):
		chain.release()
	elif event.is_action_pressed("hook"):
		chain.release()
		next_state = character_state_machine.hook_state

func on_enter():
	chain.shoot(get_viewport().get_mouse_position() - get_viewport().size * 0.5)


func state_process(delta):
	super.state_process(delta)
	
	if chain.hooked:
		character.velocity *= 0.6
	
	current_hook = chain.hooked_position - character.position
	
	if chain.hooked:
		chain_velocity = current_hook.normalized() * CHAIN_PULL
		momentum_change = chain_velocity * 0.02
		
		if chain_velocity.x / character.momentum.x < 0:
			character.momentum *= -1
		
		character.velocity += chain_velocity + character.momentum * 0.2
	else:
		# Not hooked -> no chain velocity
		chain_velocity = Vector2(0,0)
	
	# Finish being hooked
	current_hook_abs = abs(current_hook)
	if next_state == character_state_machine.dash_state or current_hook_abs.x < unhook_distance.x and current_hook_abs.y < unhook_distance.y:
		chain.release()
	
	if chain.released:
		next_state = character_state_machine.air_state

func on_exit():
	chain.released = false
