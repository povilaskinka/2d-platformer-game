extends Node

class_name EnemyState

var enemy : CharacterBody2D
var player_position := Vector2(0, 0)
var enemy_state_machine : EnemyTestStateMachine

var previous_state : EnemyState
var next_state : EnemyState

func state_input(_event : InputEvent):
	pass

func state_process(_delta):
	print(self)

func on_enter():
	pass

func on_exit():
	pass
