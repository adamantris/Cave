extends Node


# Declare member variables here. Examples:
# var a = 2
# var b = "text"
onready var cave_scene = preload("res://mods/adamantris.Cave/cave.tscn")
onready var env = preload("res://mods/adamantris.Cave/new_environment.tres")

var world_light
var cave_spawn_coord

# Called when the node enters the scene tree for the first time.
func _ready():
	PlayerData.VALID_JOURNAL_KEYS.append("cave")
	Globals._add_resource("res://mods/adamantris.Cave/Cave_Fish/cat.tres", "cat.tres")
	Globals._generate_loot_tables("fish", "cave")
	get_tree().connect("node_added", self, "on_node_add")# Replace with function body.
	
func on_node_add(node):
	

	
	if node.name == "main_zone":
		print("AAAAAAAAAAAAAAAAAa man zone AAAAAAAAAAAAAAAAAAaaaa")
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

	if node.name == "invis_walls":
		node.queue_free()

func on_main_enter(body):
	print("waaaaaaa a body entered me")
	if body.name == "player":
		var camera = body.get_node("Camera")
		var shadow = body.get_node("shadow")
		camera.set_environment(env)
		world_light.visible = false
		shadow.visible = false

func on_main_left(body):
	if body.name == "player":
		var camera = body.get_node("Camera")
		var shadow = body.get_node("shadow")
		camera.environment = null
		world_light.visible = true
		shadow.visible = true
		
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
