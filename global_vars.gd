@tool
extends Node

@export var gravity : float = 9.81 # m/s 
@export var x_scale : float = 0.01 #m/unit
@export var y_scale : float = 0.01 #m/unit 
@export var t_scale : float = 0.1 #s/unit 
@export var density_water_irl : float = 1000 #kg/m3 



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
