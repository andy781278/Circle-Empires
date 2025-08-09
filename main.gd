extends Node2D

@onready var armytween = $armytween

var initial_circles = 60 # default 15
var circles_count = 0

var offset = Global.offset

var selected = null

var year = 0
var week = 0
var worldpop = 0

var mouse_screen = Vector2.ZERO

func _ready():
	randomize()
	get_window().mode = Window.MODE_MAXIMIZED if (true) else Window.MODE_WINDOWED
	Global.main = self
	$circleSpawn.set_wait_time(randf_range(0.1,circles_count + 1))
	for i in initial_circles:
		makebrick(Global.foodBrick,Vector2(randf_range(-offset,offset),randf_range(-offset,offset)),"food")
		if i%2 == 0:
			makebrick(Global.matBrick,Vector2(randf_range(-offset,offset),randf_range(-offset,offset)),"mat")
			makebrick(Global.scienceBrick,Vector2(randf_range(-offset,offset),randf_range(-offset,offset)),"sci")
func _process(_delta):
	mouse_screen = get_viewport().get_mouse_position()
	
	if Input.is_action_just_pressed("ui_space"):
		makecircle(get_global_mouse_position())
	if Input.is_action_just_pressed("ui_e"):
		makebrick(Global.foodBrick,get_global_mouse_position(),"food")
	if Input.is_action_just_pressed("ui_1"):
		Engine.time_scale = 1
	if Input.is_action_just_pressed("ui_2"):
		Engine.time_scale = 2
	if Input.is_action_just_pressed("ui_3"):
		Engine.time_scale = 4
	if Input.is_action_just_pressed("ui_4"):
		Engine.time_scale = 8
	if Input.is_action_just_pressed("ui_5"):
		Engine.time_scale = 16
	
	if selected!=null:
		$player.position = selected.position
		$gui/circinfo/name.text = selected.dname
		match $gui/circinfo/options.selected:
			0:#general
#				var bri = []
#				for brick in selected.bricks_in_range:
#					bri.append(brick.type+": "+str(snapped(brick.size,1)))
#				var bri2 =  []
#				for brick in selected.get_node("bricks").get_children():
#					bri2.append(brick.type+": "+str(snapped(brick.size,1)))
#				var circ =  []
#				for cir in selected.in_detection:
#					circ.append(cir.name)
#				var circ2 =  []
#				for cir in selected.in_trade:
#					circ2.append(cir.name)
				var armyinfo = ""
				for army in selected.myarmies:
					armyinfo += str(army) + ": "
					armyinfo += str(army.radius)
				$gui/circinfo/info.text = \
				selected.status+\
				"\nethics: "+str(selected.ethics)+\
				"\npower rating: "+str(snapped(selected.power,0.01))+\
				"\nwealth: "+str(snapped(selected.money,0.01))+\
				"\nsize: "+str(snapped(selected.radius,0.01))+\
				"("+str(snapped(selected.radius-selected.lastsize,0.01))+")"+\
				" ("+str(snapped(selected.limit,0.01))+")"+\
				"\npopulation: "+str(snapped(selected.pop,0.01))+\
				"("+str(snapped(selected.pop-selected.lastpop,0.01))+")"+\
				"\nmilitia: "+str(snapped(selected.army,0.01))+\
				"\nstability: "+str(snapped(selected.sta,0.01))+\
				"\ntechnology: "+str(snapped(selected.tech,0.01))+\
				"\nfood: " +str(snapped(selected.food,0.01))+\
				"  mat: " +str(snapped(selected.mat,0.01))+\
				"\narmies: "+str(armyinfo)
#				"\nbricks in range: "+str(bri)+\
#				"\nbricks collected: "+str(bri2)+\
#				"\ncirc detected: "+str(circ)+\
#				"\ncirc close: "+str(circ2)
			1:#relations
				var text = ""
				for circ in selected.knowncirc:
					text += circ[0].dname +": "+ str(circ[1])+"\n"
					for i in (circ.size()-5):
						text += "    - "+str(circ[i+5])+"\n"
					#text = text+str(circ)+"\n"#circ[0].dname+"-  "+str(circ[1])+"\n\n"
					text += "\n"
				$gui/circinfo/info.text = text
			2:
				var text = ""
				for i in selected.wartargets.size():
					text += selected.dname +" "+selected.wartargets[i].dname+" war"
					text += "\n  -> War Score: "+str(selected.warscores[i])
					text += "\n  -> War Exhaustion: "+str(selected.warexhaust[i])+"%\n"
				$gui/circinfo/info.text = text
			3:
				var textx
	queue_redraw()

func makecircle(_pos = null):
	var circle_instance = Global.circle.instantiate()
	circle_instance.make_self(_pos)
	Circles.add_child(circle_instance)
#	if game_mode == "play" && player_spawned == false:
#		player_spawned = true
#		player = circle_instance

func makebrick(brick,pos,type):
	var brick_inst = brick.instantiate()
	brick_inst.position = pos
	brick_inst.rotation = randf()*PI*2
	brick_inst.type = type
	brick_inst.size = randf_range(500,1000)
	Bricks.add_child(brick_inst)

func _draw():
	#draw grid
	draw_grid()
	#draw border
	draw_rect(Rect2(Vector2(-offset,-offset),Vector2(2*offset,2*offset)),Color(0,0,0,1),false)
	
	for circ in Circles.get_children():
		if circ.status == "peace":
			draw_arc(circ.position,circ.radius,0,PI*2+PI/6,30,Color.GRAY,circ.radius/20+10)
		elif circ.status == "at war":
			draw_arc(circ.position,circ.radius,0,PI*2+PI/6,30,Color.LIGHT_CORAL,circ.radius/20+10)
		draw_circle(circ.position,circ.radius,circ.color)
		draw_circle(circ.position,circ.get_node("detectRad/collider").shape.radius,Color(0,0,0,0.02))
	for army in Armies.get_children():
		draw_circle(army.position,army.radius,army.color)
		draw_arc(army.position,army.radius,0,PI*2+PI/6,30,Color.WHITE,army.radius/35)
	if selected!=null:
		draw_circle(selected.position,selected.get_node("detectRad/collider").shape.radius,Color(0,0,0,0.02))
		for brick in selected.bricks_in_range:
			if brick == selected.bricks_in_range[0]:
				draw_line(selected.position,brick.position,Color(0,0,0,0.1),5)
			draw_line(selected.position,brick.position,Color(0,0,0,0.04),5)

func draw_grid():
	var inteval = offset*2/10
	var amount = offset*2/inteval - 1
	var line_origin = Vector2(-offset,-offset + inteval)
	var line_end = Vector2(offset,-offset + inteval)
	for i in amount:
		draw_line(line_origin,line_end,Color(0.5,0.5,0.5,0.5),1)
		line_origin.y += inteval
		line_end.y += inteval
	line_origin = Vector2(-offset,-offset)
	line_end = Vector2(-offset,offset)
	for i in amount + 1:
		draw_line(line_origin,line_end,Color(0.5,0.5,0.5,0.5),1)
		line_origin.x += inteval
		line_end.x += inteval

func _on_circleSpawn_timeout():
	$circleSpawn.set_wait_time(randf_range(0.1,circles_count + 1))
	if circles_count < initial_circles:
		makecircle()
		circles_count += 1
	else:
		$circleSpawn.stop()

func _on_time_timeout():
	worldpop = 0
	for circ in Circles.get_children():
		worldpop += circ.pop
	if week<52:
		week += 1
	else:
		week = 0
		year += 1
	$gui/overallinfo.text = "Year "+str(year)\
	+" Week "+str(week)+"\nworld pop: "+str(snapped(worldpop,0.01))
