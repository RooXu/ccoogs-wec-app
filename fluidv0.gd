@tool 
extends Node2D

@export var cols: int = 120:
	set(value):
		cols = value 
		print("setter fired")
		_resize_surface()
		_update_surface_preview()
		queue_redraw() 
@export var cell_size: float = 8.0:
	set(value):
		cell_size = value
		_update_surface_preview()
		queue_redraw()
		
@export var amplitude: float = 30.0:
	set(value):
		amplitude = value
		_update_surface_preview()
		queue_redraw()

@export var frequency: float = 0.08:
	set(value):
		frequency = value
		_update_surface_preview()
		queue_redraw()

@export var wave_number: float = 0.08:
	set(value):
		wave_number = value
		_update_surface_preview()
		queue_redraw()

@export var phase: float = 0.0:
	set(value):
		phase = value
		_update_surface_preview()
		queue_redraw()
@export var time_scale: float = 1.0
@export var baseline_y: float = 120.0:
	set(value):
		baseline_y = value
		_update_surface_preview()
		queue_redraw()
@export var depth: float = 200.0:
	set(value):
		depth = value
		_update_surface_preview()
		queue_redraw()
		
@export var area2d_path: NodePath 
@export var collision2d_path: NodePath 
@export var globals_path : NodePath

var globals
var area2d 
var collision2d 

var surface: PackedFloat32Array


func _ready() -> void:
	globals = get_node(globals_path) 
	area2d = get_node(area2d_path) 
	collision2d = get_node(collision2d_path) 
	
	_resize_surface() 
	_update_surface_preview()
	queue_redraw()
	
func _resize_surface() -> void:
	surface = PackedFloat32Array()
	surface.resize(cols)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time_scale = globals.t_scale 
	var t := Time.get_ticks_msec() / 10
	for x in range(cols):
		var px := x * cell_size
		surface[x] = baseline_y + amplitude * sin(frequency * t * time_scale - wave_number*px+ phase)

	_update_collision_polygon() 
	queue_redraw()

func sample_surface_height_at_global_x(global_x: float) -> float:
	var local_x := to_local(Vector2(global_x, 0.0)).x
	var gx := clampi(int(floor(local_x / cell_size)), 0, cols - 1)
	return surface[gx]

func is_point_underwater(global_pos: Vector2) -> bool:
	var local_pos := to_local(global_pos)
	var gx := clampi(int(floor(local_pos.x / cell_size)), 0, cols - 1)
	return local_pos.y > surface[gx]
	
func _build_water_polygon() -> PackedVector2Array: 
	if surface.is_empty():
		return [-1]
	var points := PackedVector2Array()

	# top edge of the water
	for x in range(cols):
		points.append(Vector2(x * cell_size, surface[x]))

	# close the polygon at the bottom-right and bottom-left
	points.append(Vector2((cols - 1) * cell_size,  depth))
	points.append(Vector2(0.0,  depth))
	return points

func _draw() -> void:
	var points = _build_water_polygon()
	draw_polygon(points, [Color(0.2, 0.45, 0.9, 0.8)])
	# optional surface line
	var surface_points := PackedVector2Array()
	for x in range(cols):
		surface_points.append(Vector2(x * cell_size, surface[x]))

	draw_polyline(surface_points, Color(0.8, 0.95, 1.0), 2.0, true)

func _update_collision_polygon() ->void: 
	collision2d.polygon = _build_water_polygon() 
	
func _update_surface_preview() -> void:
	if !Engine.is_editor_hint():
		print("PROCESS NOT IN EDITOR")
		return
	for x in range(cols):
		var px := x * cell_size
		surface[x] = baseline_y + amplitude * sin(wave_number * px + phase)
