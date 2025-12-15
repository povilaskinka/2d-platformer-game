extends Node

class_name CharacterStateMachine

@onready var hook_state = $Hook
@onready var ground_state = $Ground
@onready var air_state = $Air
@onready var dash_state = $Dash

@export var current_state : State
@export var animation_tree : AnimationTree
@export var character : CharacterBody2D

var states : Array[State]
var momentum_change := Vector2(0, 0)
var momentum_direction_change : bool


func _ready() -> void:	
	for child in get_children():
		if (child is State):
			states.append(child)
			child.character_state_machine = self
			
			#Set the states up with what they need to function
			child.character = character
			child.playback = animation_tree["parameters/playback"]
			
		else:
			push_warning("Child " + child.name + " is not a state for CharacterStateMachine")

func _physics_process(delta: float) -> void:
	momentum_change = current_state.momentum_change
	momentum_direction_change = current_state.momentum_direction_change
	
	if(current_state.next_state != null):
		switch_states(current_state.next_state)
	
	current_state.state_process(delta)


func check_if_can_move():
	return current_state.can_move

func switch_states(new_state : State):
	if(current_state != null):
		current_state.on_exit()
		current_state.next_state = null
	
	current_state = new_state
	
	current_state.on_enter()

func _input(event: InputEvent) -> void:
	current_state.state_input(event)
