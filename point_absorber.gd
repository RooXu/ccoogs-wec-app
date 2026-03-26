@tool
extends Node2D


@export var fluid_path: NodePath
@export var bouy: float
@export var grav: float
@export var velocity: float 
@export var drag : float
@export var virt_drum_size : float

var fluid

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	fluid = get_node(fluid_path)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#print("moving")
	var value : float = fluid.sample_surface_height_at_global_x(global_position.x)

	var diff : float = global_position.y - value
	# if the pa is submerged, the bouyancy is this 
	if diff >= virt_drum_size:
		bouy = grav*1.5 
	elif -diff >= virt_drum_size:
		bouy = 0
	# if the pa is partially submerged, the bouyancy is the percent of wetted volume 
	else:
		bouy = grav*1.5*(diff/virt_drum_size)
	
	#if fluid.is_point_underwater(global_position) :
		#let force be bouyant 
	#	global_position.y += velocity + 0.5*(-bouy+grav)
	#	velocity += -bouy+grav-drag*velocity
	#else:
		#let force be gravity 
	global_position.y += velocity + 0.5*(grav)
	if fluid.is_point_underwater(global_position) :
		velocity += grav-bouy-drag*velocity
	else: 
		velocity += grav-bouy
	
