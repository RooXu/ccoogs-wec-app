@tool
extends Node2D
var fluid
var fluid_drag
@onready var global_vars: Node= $"../globals"
var dt
var total_area 

@onready var hull_poly: CollisionPolygon2D = $Area2D/CollisionPolygon2D
@export var fluid_path: NodePath
@export var global_var_path: NodePath 
@export var Fbouy: float
@export var grav: float
@export var velocity: float 
@export var pto_drag : float
@export var mass : float
@export var position_irl_x : float
@export var position_irl_y : float
@export var reset_Toggle : bool:
	set(value):
		position_irl_y = 0 
		position.y = 0
		velocity = 0 

@export var instant_power : float = 0.0

@export var width: float = 1:
	set(value):
		width = value
		var render_width = value/global_vars.x_scale
		var render_height = height/global_vars.y_scale
		var topl = Vector2(-render_width/2,-render_height/2)
		var topr = Vector2(render_width/2,-render_height/2)
		var botr = Vector2(render_width/2,render_height/2)
		var botl = Vector2(-render_width/2,render_height/2)
		var pts: = PackedVector2Array([topl,topr,botr,botl])
		$Area2D/CollisionPolygon2D.polygon=pts


@export var height: float = 1:
	set(value):
		height = value
		var render_width = width/global_vars.x_scale
		var render_height =value/global_vars.y_scale
		var topl = Vector2(-render_width/2,-render_height/2)
		var topr = Vector2(render_width/2,-render_height/2)
		var botr = Vector2(render_width/2,render_height/2)
		var botl = Vector2(-render_width/2,render_height/2)
		var pts: = PackedVector2Array([topl,topr,botr,botl])
		$Area2D/CollisionPolygon2D.polygon=pts
		print("ho")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	fluid = get_node(fluid_path)
	global_vars = get_node(global_var_path)
	grav = global_vars.gravity
	dt = global_vars.t_scale 
	total_area = polygon_area(hull_poly.polygon)
	fluid_drag = 0.5*global_vars.density_water_irl*2*polygon_width(hull_poly.polygon)*global_vars.x_scale
	width = polygon_width(hull_poly.polygon)*global_vars.x_scale
	height = polygon_height(hull_poly.polygon)*global_vars.y_scale 
	position_irl_x = global_position.x * global_vars.x_scale 
	position_irl_y = global_position.y * global_vars.y_scale 
	velocity = 0.0 

func get_child_polygon_in_parent_space() -> PackedVector2Array:
	var pts := hull_poly.polygon 
	var out := PackedVector2Array() 
	for p in pts:
		out.append(position + p) 
	return out

func polygon_width(points: PackedVector2Array) -> float:
	if points.is_empty():
		return 0.0
	
	var min_x = points[0].x
	var max_x = points[0].x
	
	for p in points:
		if p.x < min_x:
			min_x = p.x
		if p.x > max_x:
			max_x = p.x
	
	return max_x - min_x
	
func polygon_height(points: PackedVector2Array) -> float:
	if points.is_empty():
		return 0.0
	
	var min_y = points[0].y
	var max_y = points[0].y
	
	for p in points:
		if p.y< min_y:
			min_y = p.y
		if p.y > max_y:
			max_y = p.y
	
	return max_y - min_y

func polygon_area(poly: PackedVector2Array) -> float:
	if poly.size() < 3:
		return 0.0

	var sum := 0.0
	for i in range(poly.size()):
		var j := (i + 1) % poly.size()
		sum += poly[i].x * poly[j].y
		sum -= poly[j].x * poly[i].y

	return abs(sum) * 0.5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#print("moving")
	dt = global_vars.t_scale 
	var value : float = fluid.sample_surface_height_at_global_x(global_position.x)

	
	# Calculate Bouyancy 
	var submerged_area_px := 0.0 
	var intersects = Geometry2D.intersect_polygons(get_child_polygon_in_parent_space(),
															fluid._build_water_polygon())
	for poly in intersects:
		submerged_area_px += abs(polygon_area(poly))

	var submerged_area_m3 = submerged_area_px*(global_vars.x_scale*global_vars.y_scale)
	var is_in_water = 0 
	if submerged_area_m3 != 0: 
		is_in_water = 1

	Fbouy = grav*global_vars.density_water_irl*submerged_area_m3/mass
	
	# Update State Variables 
	velocity += (grav-Fbouy-(is_in_water*fluid_drag*velocity*abs(velocity)+pto_drag*velocity)/mass)*dt
	if  is_nan(velocity):
		print("----------------------")
		print("velocity:", velocity)
		print("gravity:", grav)
		print("Fbouy", Fbouy) 
		print("Drag Acceleration: ", fluid_drag*velocity*abs(velocity)) 

	position_irl_y += velocity*dt
	global_position.y = position_irl_y / global_vars.y_scale

	instant_power = (pto_drag*velocity)*velocity
	
	queue_redraw()
	if position.y > 1000: 
		reset_Toggle = 1 
	
func _draw() -> void: 
	var pts = $Area2D/CollisionPolygon2D.polygon 
	draw_polygon(pts, [Color(0.9, 0.45, 0.9, 1)])
