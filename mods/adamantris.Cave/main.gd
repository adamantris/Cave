extends Node


# Declare member variables here. Examples:
# var a = 2
# var b = "text"

const yap_echo_id := 0

onready var cave_scene = preload("res://mods/adamantris.Cave/cave.tscn")
onready var env = preload("res://mods/adamantris.Cave/new_environment.tres")
var new_yap_bus: int

var world_light
var cave_spawn_coord

var incave = false

# Called when the node enters the scene tree for the first time.
func _ready():
	new_yap_bus = AudioServer.bus_count
	PlayerData.VALID_JOURNAL_KEYS.append("cave")
	print("this is journal keys: " + str(PlayerData.VALID_JOURNAL_KEYS))
	
	var fish_dir = Directory.new()
	var base_dir = "res://mods/adamantris.Cave/Cave_Fish/"
	var dir_changed = fish_dir.open(base_dir)
	if dir_changed == OK:
		var subdirs := []
		fish_dir.list_dir_begin(true, true)
		while true:
			var dir_name = fish_dir.get_next()
			if dir_name == "":
				break
			else:
				subdirs.append(dir_name)
				
		for subdir in subdirs:
			fish_dir.change_dir(base_dir + subdir)
			fish_dir.list_dir_begin(true, true)
			while true:
				var file_name = fish_dir.get_next()
				if file_name == "":
					break
				
				elif file_name.ends_with(".tres"):
					print("found our tres " + file_name)
					Globals._add_resource(base_dir + subdir + "/" + file_name, file_name)
					fish_dir.list_dir_end()
					break
					
				else:
					continue
		
		
		
	else:
		breakpoint
	Globals._generate_loot_tables("fish", "cave")
	get_tree().connect("node_added", self, "on_node_add")# Replace with function body.
	
	
	print("our bus count before stupid: " + str(AudioServer.bus_count))
	AudioServer.add_bus() #why isnt this 0 indexed
	AudioServer.set_bus_name(new_yap_bus, "Yapping")
	AudioServer.set_bus_send(new_yap_bus, "Master")
	
	
	
	
	var reverb_effect = AudioEffectReverb.new()
	reverb_effect.room_size = 0.37 #all the values for the effect is vibes based
	reverb_effect.damping = 0.19
	reverb_effect.predelay_feedback = 0.1
	
	var master_bus = AudioServer.get_bus_index("Master")
	var music_bus = AudioServer.get_bus_index("Music")
	
	
	AudioServer.set_bus_bypass_effects(music_bus, true)
	AudioServer.add_bus_effect(new_yap_bus, reverb_effect, 0)
	
	
	print("post audio stupidity: number of audio busses: " + str(AudioServer.bus_count) + " , do we have our yapping bus: " + str(AudioServer.get_bus_index("Yapping")) + " , do it be effecting: " + str(AudioServer.get_bus_effect_count(new_yap_bus)) + " , our audiobus count pre change: " + str(new_yap_bus))
	
func on_node_add(node):
	if node.name == "main_zone":
		var cave = cave_scene.instance()
		cave.translation = Vector3(122.815, -41.617, -36.402)
		var cave_detect = cave.get_node("CaveInterior/detection")
		var entry_detect = cave.get_node("CaveEntrance/entry_detection")
		
		cave_detect.connect("body_entered", self, "on_main_enter")
		cave_detect.connect("body_exited", self, "on_main_left")
		
		entry_detect.connect("body_entered", self, "on_entry_begin")
		entry_detect.connect("body_exited", self, "on_entry_end")
		var cave_spawn = cave.get_node("CaveInterior/Entry")
		node.add_child(cave)
		print("this is local translation: " + str(cave_spawn.translation) + " , and this is global transform origin: " + str(cave_spawn.global_transform.origin))
		cave_spawn_coord = cave_spawn.global_transform.origin
		world_light = node.get_node("../../WorldEnvironment/DirectionalLight") # main_zone -> zones -> main_map

func on_main_enter(body):
	print("waaaaaaa a body entered me")
	if body.name == "player":
		incave = true
		var camera = body.get_node("Camera")
		var shadow = body.get_node("shadow")
		camera.set_environment(env)
		world_light.visible = false
		shadow.visible = false
		
		AudioServer.lock()
		AudioServer.set_bus_effect_enabled(new_yap_bus, yap_echo_id, true)
		AudioServer.unlock()

func on_main_left(body):
	if body.name == "player":
		incave = false
		var camera = body.get_node("Camera")
		var shadow = body.get_node("shadow")
		camera.environment = null
		world_light.visible = true
		shadow.visible = true
		
		AudioServer.lock()
		AudioServer.set_bus_effect_enabled(new_yap_bus, yap_echo_id, false)
		AudioServer.unlock()
		
func on_entry_begin(body):
	if body.name == "player":
		body.set_collision_mask_bit(0, false)
		
		
func on_entry_end(body):
	if body.name == "player":
		body.set_collision_mask_bit(0, true)
		body.velocity = Vector3.ZERO
		body.global_transform.origin = cave_spawn_coord

# Note to myself:
# Game uses Bit 1 for player physics, and Bit 9 for camera stuff in staticbody
