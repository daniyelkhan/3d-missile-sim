extends Camera3D

@onready var target_node = $"../rocket" 
@export var offset: Vector3 = Vector3(0, 5, 15) 
@export var lerp_speed: float = 0.1

func _physics_process(_delta):
	if target_node:
		var target_pos = target_node.global_position + offset
		global_position = global_position.lerp(target_pos, lerp_speed)
		look_at(target_node.global_position)
