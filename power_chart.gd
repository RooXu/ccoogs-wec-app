extends Node2D

@export var x_scale_fac = 1.0 
@export var y_scale_fac = 1.0 

@export var history_size : int = 1000:
	set(value):
		if value != history_size:
			history_size = value
			print("Change Buffer Size")
			history.resize(history_size)
			history.fill(0.0)
			sum_power = 0.0 
		else:
			history_size=value 
		
	

var history : Array = [] 
var count : int = 0

var max_power = 0.0 
var avg_power = 0.0 
var sum_power = 0.0 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	history.resize(history_size) 
	history.fill(0.0) 


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if count >= history_size: 
		print("resetA",count)
		count = 0 
	history[count] = $"../Point_Absorber".instant_power 
	sum_power += history[count]
	max_power = history.max()
	count+= 1 
	if count >= history_size: 
		print("resetB",count)
		count = 0 
	sum_power -= history[count]
	avg_power = sum_power/history_size 
	
	queue_redraw() 
	
func _draw() -> void: 

	for i in range(history_size):
		draw_circle(Vector2(i*x_scale_fac,-history[i]*y_scale_fac),2.0,Color.WHITE)
	
	draw_line(Vector2(0,0),Vector2(history_size*x_scale_fac,0),Color.WHITE, 1.0)
	draw_line(Vector2(0,0),Vector2(0,-300),Color.WHITE,  1.0)
	draw_line(Vector2(0,-max_power*y_scale_fac),Vector2(history_size*x_scale_fac,-max_power*y_scale_fac),Color.WHITE,  2.0)
	draw_string(ThemeDB.fallback_font,Vector2(history_size*x_scale_fac,(-max_power)*y_scale_fac),"Maximum Power: "+ String.num(max_power,1) + "W")
	draw_line(Vector2(0,-avg_power*y_scale_fac),Vector2(history_size*x_scale_fac,-avg_power*y_scale_fac),Color.WHITE,  2.0)
	draw_string(ThemeDB.fallback_font,Vector2(history_size*x_scale_fac,(-avg_power)*y_scale_fac),"Average Power: "+ String.num(avg_power,1) + "W")
