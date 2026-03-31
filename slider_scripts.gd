extends HSlider

@export var obj_path : NodePath 
var obj
@export var property_name : StringName
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	obj = get_node(obj_path)
	value = obj.get(property_name)
	



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	obj.set(property_name,value)
