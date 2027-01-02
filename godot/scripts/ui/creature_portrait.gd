extends Control

const LocalizationScript = preload("res://scripts/ui/localization.gd")

## Animated low-poly creature preview rendered by a dedicated 3D SubViewport.

var display_name: String = "Unknown"
var element: String = "grove"
var level: int = 1
var _creature_data: Dictionary = {}
var _viewport: SubViewport
var _scene_root: Node3D
var _model_root: Node3D
var _name_label: Label


func _ready() -> void:
	_build_viewport()
	_update_name_label()
	_rebuild_model()


func _process(delta: float) -> void:
	if is_instance_valid(_model_root):
		_model_root.rotation.y += delta * 0.42


func set_creature(creature: Dictionary) -> void:
	_creature_data = creature.duplicate(true)
	var species_id: String = str(creature.get("species_id", ""))
	display_name = LocalizationScript.content_text(species_id, "name", str(creature.get("nickname", species_id)))
	level = int(creature.get("level", 1))
	var elements: Array = creature.get("elements", [])
	element = str(elements[0]) if not elements.is_empty() else "grove"
	if is_inside_tree():
		_update_name_label()
		_rebuild_model()


func _build_viewport() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(viewport_container)

	_viewport = SubViewport.new()
	_viewport.size = Vector2i(320, 220)
	_viewport.transparent_bg = true
	_viewport.own_world_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	viewport_container.add_child(_viewport)

	_scene_root = Node3D.new()
	_viewport.add_child(_scene_root)

	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#132721")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#a8c9b2")
	environment.ambient_light_energy = 0.85
	world_environment.environment = environment
	_scene_root.add_child(world_environment)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-35.0, -25.0, 0.0)
	key_light.light_color = Color("#ffe4c5")
	key_light.light_energy = 1.15
	_scene_root.add_child(key_light)
	var fill_light := DirectionalLight3D.new()
	fill_light.rotation_degrees = Vector3(-15.0, 150.0, 0.0)
	fill_light.light_color = Color("#9ad5c2")
	fill_light.light_energy = 0.42
	_scene_root.add_child(fill_light)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 1.18, 3.65)
	camera.rotation.x = deg_to_rad(-10.0)
	camera.fov = 43.0
	camera.current = true
	_scene_root.add_child(camera)

	var plinth := CylinderMesh.new()
	plinth.top_radius = 1.05
	plinth.bottom_radius = 1.10
	plinth.height = 0.10
	var plinth_instance := MeshInstance3D.new()
	plinth_instance.mesh = plinth
	plinth_instance.position = Vector3(0.0, 0.05, 0.0)
	plinth_instance.material_override = _make_material(Color("#315044"), 0.35, 0.15)
	_scene_root.add_child(plinth_instance)

	_name_label = Label.new()
	_name_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_name_label.offset_left = 5.0
	_name_label.offset_top = -27.0
	_name_label.offset_right = -5.0
	_name_label.offset_bottom = -3.0
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_label.add_theme_font_size_override("font_size", 13)
	_name_label.add_theme_color_override("font_color", Color("#e6f0dc"))
	_name_label.add_theme_color_override("font_shadow_color", Color("#101b17"))
	_name_label.add_theme_constant_override("shadow_offset_x", 1)
	_name_label.add_theme_constant_override("shadow_offset_y", 1)
	add_child(_name_label)


func _update_name_label() -> void:
	if is_instance_valid(_name_label):
		_name_label.text = "%s  ·  Lv.%d" % [display_name, level]


func _rebuild_model() -> void:
	if not is_instance_valid(_scene_root):
		return
	if is_instance_valid(_model_root):
		_model_root.queue_free()
	_model_root = Node3D.new()
	_model_root.position.y = 0.12
	_scene_root.add_child(_model_root)

	var palette: Array[Color] = _element_palette(element)
	var dark: Color = palette[0]
	var base: Color = palette[1]
	var light: Color = palette[2]
	_add_sphere(0.56, dark, Vector3(0.0, 0.66, 0.0), Vector3(1.0, 0.78, 0.9))
	_add_sphere(0.48, base, Vector3(0.0, 0.73, 0.06), Vector3(1.0, 0.82, 0.88))
	_add_sphere(0.30, base.lightened(0.08), Vector3(0.0, 1.02, 0.13))
	_add_sphere(0.075, Color("#f7f3df"), Vector3(-0.15, 1.02, 0.39))
	_add_sphere(0.075, Color("#f7f3df"), Vector3(0.15, 1.02, 0.39))
	_add_sphere(0.035, Color("#192520"), Vector3(-0.13, 1.02, 0.45))
	_add_sphere(0.035, Color("#192520"), Vector3(0.17, 1.02, 0.45))
	_add_sphere(0.13, light, Vector3(0.0, 1.32, 0.0))
	match element:
		"grove":
			_add_cone(0.19, 0.62, light, Vector3(-0.22, 1.45, 0.0))
			_add_cone(0.19, 0.62, light, Vector3(0.22, 1.45, 0.0))
		"stone":
			_add_cone(0.22, 0.52, light, Vector3(-0.28, 1.30, 0.02))
			_add_cone(0.22, 0.52, light, Vector3(0.28, 1.30, 0.02))
			_add_box(Vector3(0.16, 0.42, 0.16), dark, Vector3(0.0, 1.50, -0.02))
		"wind":
			_add_box(Vector3(0.14, 0.10, 0.88), light, Vector3(-0.60, 0.86, -0.02))
			_add_box(Vector3(0.14, 0.10, 0.88), light, Vector3(0.60, 0.86, -0.02))
		"tide":
			_add_sphere(0.18, light, Vector3(-0.45, 0.78, 0.0), Vector3(0.65, 0.4, 1.25))
			_add_sphere(0.18, light, Vector3(0.45, 0.78, 0.0), Vector3(0.65, 0.4, 1.25))
		"ember":
			_add_cone(0.28, 0.75, light, Vector3(0.38, 0.92, -0.42))
			_add_cone(0.19, 0.48, base, Vector3(0.44, 0.75, -0.60))
		_:
			_add_cone(0.18, 0.55, light, Vector3(0.0, 1.44, 0.0))


func _element_palette(value: String) -> Array[Color]:
	match value:
		"stone":
			return [Color("#59645f"), Color("#9ca79a"), Color("#d5dac3")]
		"wind":
			return [Color("#416f89"), Color("#83b6c8"), Color("#d0e7dc")]
		"tide":
			return [Color("#235f76"), Color("#55aab7"), Color("#c1e9df")]
		"ember":
			return [Color("#8b4329"), Color("#dc7646"), Color("#ffd18a")]
		_:
			return [Color("#28553b"), Color("#63a36b"), Color("#c6e19a")]


func _add_sphere(radius: float, color: Color, at: Vector3, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _make_material(color)
	instance.position = at
	instance.scale = scale_value
	_model_root.add_child(instance)
	return instance


func _add_cone(radius: float, height: float, color: Color, at: Vector3) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.015
	mesh.bottom_radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _make_material(color)
	instance.position = at
	_model_root.add_child(instance)
	return instance


func _add_box(dimensions: Vector3, color: Color, at: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _make_material(color)
	instance.position = at
	_model_root.add_child(instance)
	return instance


func _make_material(color: Color, roughness: float = 0.76, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material
