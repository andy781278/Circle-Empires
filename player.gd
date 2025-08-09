extends CharacterBody2D

var max_spd = 9000
var accel = 30000
var motion = Vector2.ZERO

func _physics_process(delta):
	var input = _direction()
	if input == Vector2.ZERO:
		applyfriction(accel/1 * delta)
	else:
		applymov(input * accel * delta)
		get_parent().selected = null
	
	set_velocity(motion)
	move_and_slide()
	motion = velocity
	
	max_spd = 9000 * $camera.zoom.x/10*(1/Engine.time_scale)
	accel = 30000 * $camera.zoom.x/10*(1/Engine.time_scale)
	
#func _input(event):
#	if event.is_action_pressed("ui_accept"):
#		if get_tree().paused == false:
#			get_tree().paused = true
#		else:
#			get_tree().paused = false

func _direction():
	var dir = Vector2.ZERO
	dir.x = int(Input.is_action_pressed("ui_right")) - int(Input.is_action_pressed("ui_left"))
	dir.y = int(Input.is_action_pressed("ui_down")) - int(Input.is_action_pressed("ui_up"))
	return dir.normalized()

func applyfriction(amt):
	if motion.length() > amt:
		motion -= motion.normalized() * amt
	else:
		motion = Vector2.ZERO

func applymov(amt):
	motion += amt * ($camera.zoom.x)
	motion = motion.limit_length(max_spd)
