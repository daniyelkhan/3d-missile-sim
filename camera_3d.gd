extends Camera3D

@export_group("Settings")
@export var look_sensitivity : float = 0.002
@export var move_speed : float = 10.0

var rotation_target : Vector3 = Vector3.ZERO
var is_rotating : bool = false

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	rotation_target = rotation

func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
				is_rotating = true
			else:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
				is_rotating = false

	if event is InputEventMouseMotion and is_rotating:
		rotation_target.y -= event.relative.x * look_sensitivity
		rotation_target.x -= event.relative.y * look_sensitivity
		rotation_target.x = clamp(rotation_target.x, deg_to_rad(-89), deg_to_rad(89))
		
		rotation = Vector3(rotation_target.x, rotation_target.y, 0)

func _process(delta):
	var move_direction = Vector3.ZERO

	if Input.is_key_pressed(KEY_W): move_direction -= transform.basis.z
	if Input.is_key_pressed(KEY_S): move_direction += transform.basis.z
	if Input.is_key_pressed(KEY_A): move_direction -= transform.basis.x
	if Input.is_key_pressed(KEY_D): move_direction += transform.basis.x
	if Input.is_key_pressed(KEY_Q): move_direction -= transform.basis.y # Down
	if Input.is_key_pressed(KEY_E): move_direction += transform.basis.y # Up
	
	if move_direction.length() > 0:
		move_direction = move_direction.normalized()
		global_position += move_direction * move_speed * delta
