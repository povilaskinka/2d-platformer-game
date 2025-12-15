extends Node

class_name State

var character_state_machine : CharacterStateMachine

@export var can_move : bool = true
@export var apply_momentum_when_not_moving : bool = true
@export var dash_activation_time : float = 0.5
var hook_state : State


var character : CharacterBody2D
var playback : AnimationNodeStateMachinePlayback
var previous_state : State
var momentum_change := Vector2(0, 0)
var momentum_direction_change : bool = false

var time_of_last_tap_right : float = 0
var time_of_last_tap_left : float = 0

# Track states

var next_state : State

#var _next_state: State = null
#
#var next_state: State:
	#get:
		#return _next_state
	#set(value):
		#if value != _next_state:
			#print("next_state set to:", value, " (from:", self.name, ")")
			## Optional: backtrace
			#prints("Backtrace:\n", get_stack())
		#_next_state = value


func state_input(_event : InputEvent):
	pass

func state_process(_delta):
	if character_state_machine.current_state != character_state_machine.hook_state:
		if Input.is_action_just_pressed("hook"):
			next_state = character_state_machine.hook_state
	
	# Activate dash
	if(Input.is_action_just_pressed("move_right")):
		if(Time.get_ticks_msec() - time_of_last_tap_right <= dash_activation_time * 1000):
			next_state = character_state_machine.dash_state
			character_state_machine.dash_state.previous_state = character_state_machine.ground_state
		else:
			time_of_last_tap_right = Time.get_ticks_msec()
	
	if(Input.is_action_just_pressed("move_left")):
		if(Time.get_ticks_msec() - time_of_last_tap_left <= dash_activation_time * 1000):
			next_state = character_state_machine.dash_state
			character_state_machine.dash_state.previous_state = character_state_machine.ground_state
		else:
			time_of_last_tap_left = Time.get_ticks_msec()

func on_enter():
	pass

func on_exit():
	pass
