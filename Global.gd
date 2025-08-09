extends Node

@onready var circle = preload("res://circle.tscn")

@onready var foodBrick = preload("res://brickScripts/foodBrick.tscn")
@onready var matBrick = preload("res://brickScripts/materialBrick.tscn")
@onready var toolBrick = preload("res://brickScripts/toolBrick.tscn")
@onready var goldBrick = preload("res://brickScripts/goldBrick.tscn")
@onready var weaponBrick = preload("res://brickScripts/weaponBrick.tscn")
@onready var factoryBrick = preload("res://brickScripts/factoryBrick.tscn")
@onready var scienceBrick = preload("res://brickScripts/scienceBrick.tscn")

@onready var army = preload("res://army.tscn")

var main
var offset = 4000 # default 2000

var relationcheck = [
	["we have a trade route established",10,2],#0
	["gifted me",15,15],#1
	["compilmented me",15,20],#2
	["I won against them",15,10],#3
	["same government type",5,2],#4
	["they are weaker",10,2],#5
	["they are a part of the alliance",50,2],#6
	["good relation with ally",15,2],#7
	["we are free from them",10,15],#8
	["signed non-aggression pact",10,2],#9
	["signed research aggrement",10,2],#10
	["we love everyone",5,2],#11
	
	["insulted me",-20,30],#12
	["I lost against them",-30,20],#13
	["they severed our trade routes",-10,15],#14
	["opposite government type",-10,2],#15
	["stranger danger",-5,15],#16
	["we hate everyone",-5,2],#17
	["our rival",-20,2],#18
	["too close",-5,2],#19
	["left our alliance",-30,20],#20
	["we are at war",-50,2],#21
	["we were at war",-10,15],#22
	["broke research aggrement",-10,15],#23
	["broke non-aggression pact",-10,15],#24
	["they rule us",-15,2],#25
	["they are a threat",-30,2],#26
	["they are more powerufl",-10,2],#27
	
	["They are pacifists",15,2],#28
	["debug",-100,2]#29
]

func checklist(target,sel):
	var newcond = []
	if target[0].power*1.1 < sel.power:
		newcond.append(relationcheck[5].duplicate())
	if target[0].power > sel.power*1.1:
		newcond.append(relationcheck[27].duplicate())
	if target[2] == true:
		newcond.append(relationcheck[0].duplicate())
	if target[3] == true:
		newcond.append(relationcheck[10].duplicate())
	if target[4] == true:
		newcond.append(relationcheck[9].duplicate())
	if target[0].ethics == sel.ethics:
		newcond.append(relationcheck[4].duplicate())
	if "pacifist" in target[0].ethics:
		newcond.append(relationcheck[28].duplicate())
	if "xenophile" in sel.ethics:
		newcond.append(relationcheck[11].duplicate())
	if "xenophobe" in sel.ethics:
		newcond.append(relationcheck[17].duplicate())
	if target[0] in sel.in_trade&&target[1] <= 50:
		newcond.append(relationcheck[19].duplicate())
	if target[0] in sel.wartargets:
		newcond.append(relationcheck[21].duplicate())
	#newcond.append(relationcheck[29].duplicate())
	#newcond.append(relationcheck[].duplicate())
	return newcond

func get_ethic():
	var ethics = []
	var opposite = 0
	var i = 0
	while i < 2:
		i+=1
		var rand_val = (randi()%8)+1
		match rand_val:
			1:
				ethics.append("militarist")
				opposite += 1
			2:
				ethics.append("pacifist")
				opposite += 1
			3:
				ethics.append("xenophobe")
				opposite += 1
			4:
				ethics.append("xenophile")
				opposite += 1
			5:
				ethics.append("materialist")
			6:
				ethics.append("authoritarian")
			7:
				ethics.append("egalitarian")
			8:
				ethics.append("scientists")
		if ethics.size()==2&&(opposite == 2||ethics[0]==ethics[1]):
			opposite -= 1
			ethics.remove(1)
			i-=1
	return ethics

func generate_name():
	return names[randi() % names.size()]

func get_brick(type):
	match type:
		"food":
			return foodBrick.instantiate()
		"mat":
			return matBrick.instantiate()
		"sci":
			return scienceBrick.instantiate()

#func new_parent(old_parent,child,new_parent):
#	old_parent.remove_child(child)
#	new_parent.add_child(child)

var names = [
	'Afghanistan',
	'Albania',
	'Algeria',
	'Andorra',
	'Angola',
	'Antigua',
	'Argentina',
	'Armenia',
	'Australia',
	'Austria',
	'Azerbaijan',
	'Bahamas',
	'Bahrain',
	'Bangladesh',
	'Barbados',
	'Belarus',
	'Belgium',
	'Belize',
	'Benin',
	'Bhutan',
	'Bolivia',
	'Bosnia','Herzegovina',
	'Botswana',
	'Brazil',
	'Brunei',
	'Bulgaria',
	'Burkina',
	'Burundi',
	'Cambodia',
	'Cameroon',
	'Canada',
	'Cape Verde',
	'Central African Rep',
	'Chad',
	'Chile',
	'China',
	'Colombia',
	'Comoros',
	'Congo',
	'Costa Rica',
	'Croatia',
	'Cuba',
	'Cyprus',
	'Czech Republic',
	'Denmark',
	'Djibouti',
	'Dominica',
	'Dominican Republic',
	'East Timor',
	'Ecuador',
	'Egypt',
	'El Salvador',
	'Equatorial Guinea',
	'Eritrea',
	'Estonia',
	'Ethiopia',
	'Fiji',
	'Finland',
	'France',
	'Gabon',
	'Gambia',
	'Georgia',
	'Germany',
	'Ghana',
	'Greece',
	'Grenada',
	'Guatemala',
	'Guinea',
	'Guinea-Bissau',
	'Guyana',
	'Haiti',
	'Honduras',
	'Hungary',
	'Iceland',
	'India',
	'Indonesia',
	'Iran',
	'Iraq',
	'Ireland',
	'Israel',
	'Italy',
	'Ivory Coast',
	'Jamaica',
	'Japan',
	'Jordan',
	'Kazakhstan',
	'Kenya',
	'Kiribati',
	'North Korea',
	'South Korea',
	'Kosovo',
	'Kuwait',
	'Kyrgyzstan',
	'Laos',
	'Latvia',
	'Lebanon',
	'Lesotho',
	'Liberia',
	'Libya',
	'Liechtenstein',
	'Lithuania',
	'Luxembourg',
	'Macedonia',
	'Madagascar',
	'Malawi',
	'Malaysia',
	'Maldives',
	'Mali',
	'Malta',
	'Marshall Islands',
	'Mauritania',
	'Mauritius',
	'Mexico',
	'Micronesia',
	'Moldova',
	'Monaco',
	'Mongolia',
	'Montenegro',
	'Morocco',
	'Mozambique',
	'Myanmar',
	'Namibia',
	'Nauru',
	'Nepal',
	'Netherlands',
	'New Zealand',
	'Nicaragua',
	'Niger',
	'Nigeria',
	'Norway',
	'Oman',
	'Pakistan',
	'Palau',
	'Panama',
	'Papua',
	'New Guinea',
	'Paraguay',
	'Peru',
	'Philippines',
	'Poland',
	'Portugal',
	'Qatar',
	'Romania',
	'Russia',
	'Rwanda',
	'St Kitts',
	'Nevis',
	'St Lucia',
	'Saint Vincent',
	'Samoa',
	'San Marino',
	'Sao Tome',
	'Saudi Arabia',
	'Senegal',
	'Serbia',
	'Seychelles',
	'Sierra Leone',
	'Singapore',
	'Slovakia',
	'Solomon Islands',
	'Somalia',
	'South Africa',
	'South Sudan',
	'Spain',
	'Sri Lanka',
	'Sudan',
	'Suriname',
	'Swaziland',
	'Sweden',
	'Switzerland',
	'Syria',
	'Taiwan',
	'Tajikistan',
	'Tanzania',
	'Thailand',
	'Togo',
	'Tonga',
	'Trinidad',
	'Tobago',
	'Tunisia',
	'Turkey',
	'Turkmenistan',
	'Tuvalu',
	'Uganda',
	'Ukraine',
	'United Arab Emirates',
	'United Kingdom',
	'England',
	'Scotland',
	'United States',
	'Uruguay',
	'Uzbekistan',
	'Vanuatu',
	'Vatican City',
	'Venezuela',
	'Vietnam',
	'Yemen',
	'Zambia',
	'Zimbabwe',
	'The Holy Nation',
	'Bad Teeth',
	'Blister Hill',
	'Stack',
	'Shek Kingdom',
	'Admag',
	'Squin',
	'United Cities',
	'Drifter\'s Last',
	'Catun',
	'Clownsteady',
	'Bark',
	'Brink',
	'Sho-Battai',
	'Stoat',
	'Heft',
	'Heng',
	'Tech Hunters',
	'Black Scratch',
	'Flats Lagoon',
	'Mourn',
	'World\'s End',
	'The Hub',
	'Mongrel',
	'Shark',
	'Spring',
	'Black Desert City',
	'Hostile Factions',
	'Cannibal Capital',
	'Cat-Lon\'s Exile',
	'Fish Isle',
	'Southern Hive',
	'Capital Cities',
	'Alaska','Alabama','Arkansas','American Samoa','Arizona','California','Colorado','Connecticut','District of Columbia','Delaware','Florida','Georgia','Guam','Hawaii','Iowa','Idaho','Illinois','Indiana','Kansas','Kentucky','Louisiana','Massachusetts','Maryland','Maine','Michigan','Minnesota','Missouri','Mississippi','Montana','North Carolina','North Dakota','Nebraska','New Hampshire','New Jersey','New Mexico','Nevada','New York','Ohio','Oklahoma','Oregon','Pennsylvania','Puerto Rico','Rhode Island','South Carolina','South Dakota','Tennessee','Texas','Utah','Virginia','Virgin Islands','Vermont','Washington','Wisconsin','West Virginia','Wyoming'
]
