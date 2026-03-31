@tool
extends Label

var counter := 0

var parent 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	parent = get_parent()
	text = str(parent.instant_power)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta:float = 24) -> void:
	counter += 1
	if counter >=30:
		counter = 0 
		text = str(parent.instant_power)
	pass
