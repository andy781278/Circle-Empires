extends Camera2D

var zoom_speed = 0.005

func _process(_delta):
	if Input.is_action_pressed("ui_scroll_down"):
		zoom *= Vector2(1+zoom_speed,1+zoom_speed)
	if Input.is_action_pressed("ui_scroll_up"):
		zoom *= Vector2(1-zoom_speed,1-zoom_speed)
