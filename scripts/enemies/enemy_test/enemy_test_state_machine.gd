extends Node

class_name EnemyTestStateMachine

@onready var idle_state = $EnemyTestIdle
@onready var follow_state = $EnemyTestFollow
@onready var attack_state = $EnemyTestAttack

@export var enemy : CharacterBody2D
@export var current_state : EnemyState

var states : Array[EnemyState]


func _ready() -> void:	
	for child in get_children():
		if (child is EnemyState):
			states.append(child)
			
			#Set the states up with what they need to function
			child.enemy = enemy
			child.enemy_state_machine = self
			
		else:
			push_warning("Child " + child.name + " is not a state for CharacterStateMachine")

func _physics_process(delta: float) -> void:
	if(current_state.next_state != null):
		switch_states(current_state.next_state)
	
	current_state.state_process(delta)

func switch_states(new_state : EnemyState):
	if(current_state != null):
		current_state.on_exit()
		current_state.next_state = null
	
	current_state = new_state
	
	current_state.on_enter()

func _input(event: InputEvent) -> void:
	current_state.state_input(event)
