extends Label


@export var obj_path : NodePath 
var obj
@export var property_name : StringName
@export var var_name : String 
@export var var_units : String 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	obj = get_node(obj_path)
	text = var_name+": " + String.num(obj.get(property_name),1) + " " + var_units
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	text = var_name+": " + String.num(obj.get(property_name),1) + " " + var_units
