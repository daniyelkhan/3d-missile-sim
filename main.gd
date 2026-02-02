extends Node3D

# --- 1. NODE REFERENCES ---
@onready var rocket = $rocket
@onready var follow_cam = find_child("rocketcamera", true, false)
@onready var free_cam = find_child("Camera3D", true, false)

# Telemetry Labels
@onready var lbl_fuel = find_child("fuel_left", true, false)
@onready var lbl_dist = find_child("distance_trevelled", true, false)
@onready var lbl_height = find_child("max_height", true, false)
@onready var lbl_time = find_child("time_label", true, false)
@onready var lbl_compass = find_child("camera_direction", true, false)

# Buttons
@onready var btn_launch = find_child("LaunchButton", true, false)
@onready var btn_restart = find_child("RestartButton", true, false)

func _ready():
	if btn_restart:
		btn_restart.pressed.connect(_on_restartbtn_pressed)

func _process(_delta):

	if rocket and not rocket.is_flying:
		rocket.update_pad_visuals(_collect_ui())

	if rocket and rocket.is_flying:
		_update_telemetry_ui()

	_update_compass()

# --- 2. CAMERA & COMPASS LOGIC ---
func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_K:
		if follow_cam.is_current():
			free_cam.make_current()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE 
		else:
			follow_cam.make_current()

func _update_compass():
	var active_cam = get_viewport().get_camera_3d()
	if not active_cam or not lbl_compass: return

	var forward = -active_cam.global_transform.basis.z
	var angle = fposmod(rad_to_deg(atan2(forward.x, forward.z)), 360.0)
	
	var dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW", "N"]
	var dir_text = dirs[round(angle / 45.0)]
	
	lbl_compass.text = "Heading: " + str(int(angle)) + "° " + dir_text

# --- 3. TELEMETRY & UI SYNC ---
func _update_telemetry_ui():
	# Update labels using the "snapped" function for clean numbers
	if lbl_fuel: lbl_fuel.text = "Fuel: " + str(snapped(rocket.fuel_mass, 0.1)) + " kg"
	if lbl_dist: lbl_dist.text = "Range: " + str(snapped(rocket.max_dist, 1)) + " m"
	if lbl_height: lbl_height.text = "Max Alt: " + str(snapped(rocket.max_h, 1)) + " m"
	if lbl_time: lbl_time.text = "Time: " + str(snapped(rocket.flight_time, 0.1)) + " s"

func _collect_ui() -> Dictionary:
	return {
		"m_dry": _get_val("mass_dry"),
		"m_fuel": _get_val("mass_fuel"),
		"thrust": _get_val("thrust"),
		"isp": _get_val("isp"),
		"drag_c": _get_val("drag_c"),
		"area": _get_val("area"),
		"cop_y": _get_val("cop_y"),
		"angle_x": _get_val("angle x"),
		"angle_z": _get_val("angle z")
	}

func _get_val(n_name: String) -> float:
	var node = find_child(n_name, true, false)
	if node is SpinBox: return node.value
	if node is LineEdit: return node.text.to_float()
	return 0.0



func _on_launch_button_pressed() -> void:
	var data = _collect_ui()
	var results = rocket.get_mission_prediction(data)
	
	if results.can_fly:
		btn_launch.disabled = true
		btn_launch.text = "T-MINUS 2..."
		print("PREDICTED APOGEE: ", results.max_height, "m")
		
		# 2-Second Ignition Wait
		await get_tree().create_timer(2.0).timeout
		
		# IGNITION
		rocket.start_launch(data)
		btn_launch.text = "FLIGHT ACTIVE"
	else:
		btn_launch.text = "ABORT: " + results.reason



func _on_restartbtn_pressed() -> void:
	get_tree().reload_current_scene()
