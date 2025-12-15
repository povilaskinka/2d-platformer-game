extends CharacterBody2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_tree : AnimationTree = $AnimationTree
@onready var character_state_machine : CharacterStateMachine = $CharacterStateMachine
@onready var healthbar = $CanvasLayer/HealthBar

@export var speed : float = 200.0
@export var momentum_decay_curve : Curve
@export var momentum_rampup_curve : Curve
@export var momentum_direction_change_smoothing : float = 50
@export var momentum_direction_change_smoothing_onset : float = -40
@export var vertical_momentum_decay_speed : float = 4
@export var horizontal_momentum_decay_speed : float = 6

@export_range(0, 1) var deceleration = 0.2
@export_range(0, 1) var acceleration = 0.2

const MAX_HEALTH = 100

var health : int
var vulnerable : bool = true

var can_shoot : bool = true
var bullets_shot : int = 8
signal shoot(position: Vector2, direction: Vector2, bullet_count: int)

var knockback: Vector2 = Vector2.ZERO
var knockback_timer: float = 0.0

var momentum := Vector2(0, 0)
var max_momentum := Vector2(150, 150)
var is_moving : bool = false

var wall_jump_completed : bool = true
var wall_jump_length : float = 0.2
var wall_jump_timer : float = 0

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var direction : Vector2 = Vector2.ZERO

func _ready() -> void:
	animation_tree.active = true
	health = MAX_HEALTH
	healthbar.init_health(health)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot") and can_shoot:
		shoot.emit(global_position, (get_viewport().get_mouse_position() - get_viewport().size * 0.5).normalized(), bullets_shot)
		can_shoot = false
		$Timers/ShootCooldown.start()

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

	# Get the input direction and handle the movement/deceleration.
	direction = Input.get_vector("move_left", "move_right", "jump", "down")
	
	#Control to move or not to move
	if direction.x != 0 && character_state_machine.check_if_can_move():
		velocity.x = move_toward(velocity.x, direction.x * speed + momentum.x, speed * acceleration)
		if abs(momentum) < max_momentum and wall_jump_completed:
			momentum.x += direction.x * 2 * momentum_rampup_curve.sample(abs(momentum.x) / max_momentum.x)
		is_moving = true
	else:
		is_moving = false
	
	# Apply momentum when not moving
	if character_state_machine.current_state.apply_momentum_when_not_moving and !is_moving or (is_on_floor() and is_on_wall()):
		velocity.x = momentum.x * 2
		if is_on_floor():
			momentum_decay_x()
	
	# Vertical momentum decay
	velocity.y += momentum.y
	if momentum.y != 0:
		if momentum.y < - vertical_momentum_decay_speed / 2:
			momentum.y += vertical_momentum_decay_speed
		elif momentum.y > vertical_momentum_decay_speed / 2:
			momentum.y -= vertical_momentum_decay_speed
		else:
			momentum.y = 0
	
	# Handle momentum when changing directions
	if direction.x * momentum.x < momentum_direction_change_smoothing_onset:
		momentum.x += momentum_direction_change_smoothing * direction.x
	
	# Update momentum from actions done in states
	if abs(momentum.x) < max_momentum.x:
		momentum += character_state_machine.momentum_change
	
	if character_state_machine.momentum_direction_change:
		wall_jump_completed = false
		wall_jump_timer = wall_jump_length
		momentum.x *= -1
	
	# Handle knockback that the player takes
	if knockback_timer > 0.0:
		velocity = knockback
		momentum.x += velocity.x * 0.05
		knockback_timer -= delta
		if knockback_timer <= 0.0:
			knockback = Vector2.ZERO
	
	wall_jump()


	move_and_slide()
	update_animation()
	update_facing_direction()
	

func update_animation():
	animation_tree.set("parameters/Move/blend_position", direction.x)

func update_facing_direction():
	if direction.x > 0:
		sprite.flip_h = false
	elif direction.x < 0:
		sprite.flip_h = true

func momentum_decay_x():
	var momentum_decay_curve_temp = momentum_decay_curve.sample(abs(momentum.x) / max_momentum.x)
	if momentum.x != 0:
		if momentum.x > horizontal_momentum_decay_speed / 2:
			momentum.x -= horizontal_momentum_decay_speed * momentum_decay_curve_temp
		elif momentum.x < - horizontal_momentum_decay_speed / 2:
			momentum.x += horizontal_momentum_decay_speed * momentum_decay_curve_temp
		else:
			momentum.x = 0

func wall_jump():
	if !wall_jump_completed:
		wall_jump_timer -= get_physics_process_delta_time()
	if wall_jump_timer <= 0:
		wall_jump_completed = true

func get_damage(amount):
	if vulnerable:
		health -= amount
		healthbar.health = health
		vulnerable = false
		$Timers/InvincibilityTimer.start()
		
		if health <= 0:
			get_tree().reload_current_scene()
		
		var tween = create_tween()
		tween.tween_property($Sprite2D, "material:shader_parameter/amount", 1.0, 0.0)
		tween.tween_property($Sprite2D, "material:shader_parameter/amount", 0.0, 0.1).set_delay(0.2)

func _on_invincibility_timer_timeout() -> void:
	vulnerable = true

func apply_knockback(knockback_direction: Vector2, force: float, knockback_duration: float) -> void:
	knockback = knockback_direction * force
	knockback_timer = knockback_duration


func _on_shoot_cooldown_timeout() -> void:
	can_shoot = true
