extends CharacterBody3D

@export var move_speed: float = 3.2
@export var look_sensitivity: float = 0.0032

const WORLD_WIDTH: float = 52.0
const WORLD_DEPTH: float = 15.0
const PLAYER_RADIUS: float = 0.55

var _camera_yaw: float = PI
var _camera_pitch: float = -0.12
var _look_active: bool = false
var _walk_phase: float = 0.0
var _is_moving: bool = false
var _camera_pivot: Node3D
var _camera: Camera3D
var _visual_root: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _left_arm: Node3D
var _right_arm: Node3D


func _ready() -> void:
	_create_explorer_model()
	_create_follow_camera()


func _unhandled_input(event: InputEvent) -> void:
	if not is_physics_processing():
		_look_active = false
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_look_active = event.pressed
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _look_active else Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and _look_active:
		_camera_yaw -= event.relative.x * look_sensitivity
		_camera_pitch = clampf(_camera_pitch - event.relative.y * look_sensitivity, -0.48, 0.18)


func _physics_process(delta: float) -> void:
	var input_vector: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var right := Vector3(cos(_camera_yaw), 0.0, sin(_camera_yaw))
	var forward := Vector3(-sin(_camera_yaw), 0.0, -cos(_camera_yaw))
	var direction: Vector3 = right * input_vector.x + forward * -input_vector.y
	if direction.length_squared() > 1.0:
		direction = direction.normalized()

	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	velocity.y = 0.0
	move_and_slide()
	position.x = clampf(position.x, PLAYER_RADIUS, WORLD_WIDTH - PLAYER_RADIUS)
	position.z = clampf(position.z, PLAYER_RADIUS, WORLD_DEPTH - PLAYER_RADIUS)

	var was_moving: bool = _is_moving
	_is_moving = direction.length_squared() > 0.001
	if _is_moving:
		_walk_phase += delta * 10.5
		var target_yaw: float = atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * 11.0, 0.0, 1.0))
		if _left_leg != null:
			_left_leg.rotation.x = sin(_walk_phase) * 0.58
			_right_leg.rotation.x = -sin(_walk_phase) * 0.58
			_left_arm.rotation.x = -sin(_walk_phase) * 0.42
			_right_arm.rotation.x = sin(_walk_phase) * 0.42
	elif was_moving:
		_left_leg.rotation = Vector3.ZERO
		_right_leg.rotation = Vector3.ZERO
		_left_arm.rotation = Vector3.ZERO
		_right_arm.rotation = Vector3.ZERO

	if _visual_root != null:
		_visual_root.position.y = absf(sin(_walk_phase * 2.0)) * 0.045 if _is_moving else 0.0
	if _camera_pivot != null:
		_camera_pivot.rotation.y = _camera_yaw - rotation.y
		_camera_pivot.rotation.x = _camera_pitch


func _create_follow_camera() -> void:
	_camera_pivot = Node3D.new()
	_camera_pivot.name = "CameraPivot"
	_camera_pivot.position = Vector3(0.0, 1.25, 0.0)
	add_child(_camera_pivot)

	_camera = Camera3D.new()
	_camera.name = "Camera3D"
	_camera.position = Vector3(0.0, 3.55, 7.0)
	_camera.rotation.x = deg_to_rad(-24.0)
	_camera.fov = 66.0
	_camera.current = true
	_camera_pivot.add_child(_camera)


func _create_explorer_model() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "ExplorerModel"
	add_child(_visual_root)

	var coat := _make_material(Color("#34776c"))
	var coat_dark := _make_material(Color("#24534b"))
	var scarf := _make_material(Color("#d8aa61"))
	var skin := _make_material(Color("#e8b88f"))
	var hair := _make_material(Color("#59402f"))
	var green := _make_material(Color("#41664a"))
	var leaf := _make_material(Color("#a5c987"))
	var leather := _make_material(Color("#80603e"))
	var boot := _make_material(Color("#343a31"))
	var brass := _make_material(Color("#d8bb78"), 0.45, 0.35)

	_add_capsule(_visual_root, 0.31, 0.78, coat, Vector3(0.0, 1.03, 0.0), Vector3(0.90, 1.0, 0.72))
	_add_box(_visual_root, Vector3(0.43, 0.49, 0.19), leather, Vector3(0.0, 1.12, -0.27))
	_add_box(_visual_root, Vector3(0.48, 0.13, 0.18), scarf, Vector3(0.0, 1.28, 0.22))
	_add_sphere(_visual_root, 0.245, skin, Vector3(0.0, 1.73, 0.035))
	_add_sphere(_visual_root, 0.25, hair, Vector3(0.0, 1.86, -0.015), Vector3(1.0, 0.50, 0.90))
	_add_cylinder(_visual_root, 0.29, 0.09, green, Vector3(0.0, 1.99, 0.0))
	_add_cylinder(_visual_root, 0.20, 0.22, green, Vector3(0.0, 2.10, 0.0))
	_add_box(_visual_root, Vector3(0.37, 0.045, 0.035), leaf, Vector3(0.0, 2.20, 0.015))
	_add_sphere(_visual_root, 0.045, boot, Vector3(-0.09, 1.74, 0.245), Vector3(0.55, 0.65, 0.45))
	_add_sphere(_visual_root, 0.045, boot, Vector3(0.09, 1.74, 0.245), Vector3(0.55, 0.65, 0.45))
	_add_sphere(_visual_root, 0.065, brass, Vector3(0.04, 1.14, 0.28))
	_add_box(_visual_root, Vector3(0.22, 0.16, 0.39), boot, Vector3(-0.15, 0.10, 0.08))
	_add_box(_visual_root, Vector3(0.22, 0.16, 0.39), boot, Vector3(0.15, 0.10, 0.08))

	_left_leg = _make_limb(Vector3(-0.15, 0.65, 0.0), boot, 0.12, 0.47)
	_right_leg = _make_limb(Vector3(0.15, 0.65, 0.0), boot, 0.12, 0.47)
	_left_arm = _make_limb(Vector3(-0.37, 1.15, 0.0), coat_dark, 0.105, 0.56)
	_right_arm = _make_limb(Vector3(0.37, 1.15, 0.0), coat_dark, 0.105, 0.56)


func _make_limb(at: Vector3, material: Material, radius: float, height: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = at
	_visual_root.add_child(pivot)
	_add_capsule(pivot, radius, height, material, Vector3(0.0, -height * 0.40, 0.0))
	return pivot


func _add_box(parent: Node3D, dimensions: Vector3, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	return _add_mesh(parent, mesh, material, at)


func _add_capsule(parent: Node3D, radius: float, height: float, material: Material, at: Vector3, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var instance := _add_mesh(parent, mesh, material, at)
	instance.scale = scale_value
	return instance


func _add_sphere(parent: Node3D, radius: float, material: Material, at: Vector3, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var instance := _add_mesh(parent, mesh, material, at)
	instance.scale = scale_value
	return instance


func _add_cylinder(parent: Node3D, radius: float, height: float, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	return _add_mesh(parent, mesh, material, at)


func _add_mesh(parent: Node3D, mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


func _make_material(color: Color, roughness: float = 0.82, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material
