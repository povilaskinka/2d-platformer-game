extends State

class_name LandingState

@export var landing_animation_name : String = "landing"
@export var ground_state : State

func state_process(delta):
	super.state_process(delta)

func _on_animation_tree_animation_finished(animation_name: StringName) -> void:
	if(animation_name == landing_animation_name):
		next_state = ground_state
