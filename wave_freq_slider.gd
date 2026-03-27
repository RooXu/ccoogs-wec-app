extends HSlider

@export var fluid_path : NodePath 
var fluid
@export var property_name : StringName
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	fluid = get_node(fluid_path)
	fluid.frequency = 0.08
	value = fluid.get(property_name)
	



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	fluid.set(property_name,value)
