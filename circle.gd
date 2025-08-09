extends CharacterBody2D

var radius
var color
var speed = 30
var growth_amt = 0.05
var bounciness = 1
@onready var dRange = $detectRad
var offset = Global.offset

var status = "peace" #peace, at war, revolution
var ethics = []

var doing = null #priority = ensure stats are high

var alliance = null
var protector = null

var pop = 0 #monarc
var sta = 0 #commun
var money = 0 #republ
var army = 0 #facist
var tech = 0#social

var food = 0 #gained thru food brick
var mat = 0 #gained thru resource brick
var tools = 0 #gained thru factory brick

#var brick_cap = 1
var lastpop = 0
var lastsize = 0

var power = 0

var limit = 0

var leader
var dname

var bricks_in_range = []
var in_detection = []
#can declare war, interact basically, acknowledge existance
var in_trade = []
#can make trade routes, alliances, more destructive wars? merging?

var knowncirc = []#empires known,relations

var myarmies = []

var wartargets = []
var warscores = []
var warexhaust = []

var dir = 0
var motion = Vector2.ZERO
var mouseon = false

func _ready():
	SignalManager.connect("dead",Callable(self,"someone_died"))
	$sizeTween.interpolate_property(self,"radius",10,radius,1,Tween.TRANS_QUAD,Tween.EASE_OUT)
	$sizeTween.start()
	await get_tree().create_timer(1).timeout
	$cycle.start()

func make_self(_pos = null):
	if _pos == null:
		position = Vector2(randf_range(-offset,offset),randf_range(-offset,offset))
	else:
		position = _pos
	radius = randf_range(50,100)#50,100
	color = Color8(randf_range(50,255),randf_range(50,255),randf_range(50,255),255)
	$collider.shape.radius = radius
	name = Global.generate_name()
	dname = name
	$name.text = name
	dir = randf_range(0,2*PI)
	motion = Vector2(cos(dir),sin(dir)).normalized()*randf_range(speed/2,speed)
	pop = randf_range(10,40)#1 stands for 1000 people
	ethics.append_array(Global.get_ethic())

func _physics_process(_delta):
	motion = Vector2(cos(dir),sin(dir)).normalized()*speed
	set_velocity(motion)
	move_and_slide()
	motion = velocity
	
	food += 0.1*(radius/50)
	power = (pop*0.3)+(army*0.4)+(radius*0.3)+(tech/2)
	tech += 0.001*(pop*0.1)
	
	if Input.is_action_just_pressed("ui_select")&&mouseon:
		Global.main.selected = self
	
	var moved = false
	for brick in bricks_in_range:
		if !moved&&radius>limit*1.1:
			var brick_vec = -(brick.position - position)/1000
			brick.apply_force(brick_vec, Vector2(randf_range(-20,20),randf_range(-20,20)))
		moved = true
		brick.size -= 0.01
		match brick.type:
			"food":
				food += 0.5 # 1 food feeds 100 people
			"mat":
				mat += 0.25
			"sci":
				tech += 0.005
	limit = 0
	for brick in $bricks.get_children():
		limit += brick.size/10
		match brick.type:
			"food":
				food += 1 # 1 food feeds 100 people
				brick.size -= 0.02#0.02
			"mat":
				mat += 0.5+(0.1*pop/100)
				brick.size -= 0.02*(pop/100)
			"sci":
				tech += 0.01+(0.005*pop/100)
				brick.size -= 0.02*(pop/100)
	
	if radius <= 10:
		kill_self()
	
	$detectRad/collider.shape.radius = radius*5
	$touch_rad/collider.shape.radius = radius
	$collider.shape.radius = radius
	if radius>30:
		$name.get("custom_fonts/font").size = radius*0.6
	$name.position.x = -$name.size.x/2
	$name.position.y = -$name.size.y/2.5

func _on_cycle_timeout():
	lastpop = pop
	lastsize = radius
	money += pop/20 - army/7
	
	if status == "at war":
		if wartargets.size() == 0:
			status = "peace"
		if army<pop/3:
			var mta = (pop/10)/3 #it takse 1 money to convert 1 pop to 1 army?
			pop -= mta
			army += mta
			money -= mta
	else:
		if army<pop/4:
			var mta = (pop/10)*0.25 #it takse 1 money to convert 1 pop to 1 army?
			pop -= mta
			army += mta
			money -= mta
	for brick in $bricks.get_children():
		var brick_vec = Vector2(randf_range(-20,20),randf_range(-20,20))-(brick.position.normalized()*50)
		brick.apply_impulse(brick_vec, Vector2(randf_range(-20,20),randf_range(-20,20)))
	if food > 0:
		food -= (pop/100*30)+(army/50*30)
		pop = (pop*1.001)+(food/100)
	else:
		food = 0
		pop *= 0.95
		army *= 0.9
	if mat > 0:
		change_size(mat/100)
		mat = 0
	
	for i in knowncirc.size():
		knowncirc[i][1] = 0
		knowncirc[i] += (Global.checklist(knowncirc[i],self))
		if knowncirc[i].size()>5:
			var setremove = []
			for j in (knowncirc[i].size()-5):
				if knowncirc[i][j+5][2] > 1:
					knowncirc[i][j+5][2] -= 1
					knowncirc[i][1] += knowncirc[i][j+5][1]
				else:
					setremove.append(knowncirc[i][j+5])
			for inst in setremove:
				knowncirc[i].erase(inst)
		if wartargets.size() == 0&&army>=20&&!"pacifist" in ethics\
		&&randf()<pow((min(float(knowncirc[i][1]),0)/100),2):
			declare_war(knowncirc[i][0])
	
	if wartargets.size()>0&&myarmies.size()==0&&randf()>0.5&&army>=pop*0.2:
		generate_army()
	
	for i in wartargets.size():
		warexhaust[i] += 0.5
		if !wartargets[i] in in_trade:
			dir = rad_to_deg((position-wartargets[i].position).angle())
		if warscores[i] >= 100:
			surrender()

func declare_war(nation):
	wartargets.append(nation)
	warscores.append(0)
	warexhaust.append(0)
	status = "at war"
	nation.wartargets.append(self)
	nation.status = "at war"
	nation.warscores.append(0)
	nation.warexhaust.append(0)

func generate_army():
	var newarmy = Global.army.instantiate()
	newarmy.position = position
	newarmy.color = color
	newarmy.radius = army*0.7
	newarmy.enemy = wartargets[randi()%wartargets.size()]
	newarmy.ownr = self
	newarmy.dname = dname + "\narmy"
	army *= 0.3
	myarmies.append(newarmy)
	Armies.add_child(newarmy)

func change_size(amt):
	$sizeTween.interpolate_property(self,"radius",radius,radius+amt,0.45,Tween.TRANS_QUAD,Tween.EASE_OUT)
	$sizeTween.start()

func kill_self():
	for brick in $bricks.get_children():
		var newbody = Global.get_brick(brick.type)
		newbody.type = brick.type
		newbody.size = brick.size
		Bricks.add_child(newbody)
		newbody.position = position
	Circles.remove_child(self)
	SignalManager.emit_signal("dead",self)
	for armi in myarmies:
		armi.kill_self()
	if Global.main.selected == self:
		Global.main.selected = null
	surrender()
	queue_free()

func surrender():
	status = "peace"
	for i in wartargets.size():
		var id = wartargets[0].wartargets.find(self)
		wartargets[0].wartargets.remove(id)
		wartargets[0].warscores.remove(id)
		wartargets[0].warexhaust.remove(id)
	wartargets = []
	warscores = []
	warexhaust = []

func someone_died(who):
	for i in knowncirc.size():
		if who in knowncirc[i-1]:
			knowncirc.erase(knowncirc[i-1])

func _on_moveTimer_timeout():
	dir += randf_range(-PI/4,PI/4)
	$moveTimer.wait_time = randf_range(0.2,0.3)
	$moveTimer.start()

func _on_detectRad_area_entered(area):
	var known = []
	for circ in knowncirc:
		known.append(circ[0])
	if area.get_parent().is_in_group("circle")&&area.get_parent()!=self\
	&&!area.is_in_group("touch")&&!area.get_parent() in known:
		var new_circ = []
		new_circ.append(area.get_parent())#other circ 0
		new_circ.append(0)#overall relation 1
		new_circ.append(false)#trade route 2
		new_circ.append(false)#research aggrement 3
		new_circ.append(false)#non-aggression agreement 4
#		new_circ.append()
		
		knowncirc.append(new_circ)
		in_detection.append(area.get_parent())
	
func _on_detectRad_area_exited(area):
	if in_detection.find(area.get_parent())!= -1&&\
	!area.is_in_group("touch"):
		in_detection.erase(area.get_parent())
func _on_detectRad_body_entered(body):
	if body.is_in_group("brick")&&!body in $bricks.get_children()&&!body.owned:
		bricks_in_range.append(body)
	if body.is_in_group("circle")&&body!=self:
		in_trade.append(body)
func _on_detectRad_body_exited(body):
	if bricks_in_range.find(body) != -1:
		bricks_in_range.erase(body)
	if in_trade.find(body)!=-1:
		in_trade.erase(body)
func _on_circle_mouse_entered():
	mouseon = true
func _on_circle_mouse_exited():
	mouseon = false
func _on_touch_rad_body_entered(body):
	if body.is_in_group("army")&&body.ownr in wartargets:
		var dmg = max(body.radius - (army*1.3),0)
		army -= body.radius*0.7
		army = max(army,0)
		
		if radius-dmg < 0:
			body.ownr.change_size(radius/10)
			if money>0:
				body.ownr.money += money
				money = 0
		else:
			body.ownr.change_size(dmg/10)
			if money > 0:
				body.ownr.money += money * 0.1
				money *= 0.9
		var score = ((dmg/2)/radius)*200
		warscores[wartargets.find(body.ownr)] -= score
		body.ownr.warscores[body.ownr.wartargets.find(self)] += score
		
		change_size(-dmg/2)
		body.kill_self()
		
	if body.is_in_group("brick")&&!body in $bricks.get_children()\
	&&!body.owned&&radius>limit*1.1:
		sta -= 10
		bricks_in_range.erase(body)
		var newbody = Global.get_brick(body.type)
		newbody.type = body.type
		newbody.size = body.size
		newbody.owned = true
		body.queue_free()
		$bricks.call_deferred("add_child",newbody)
