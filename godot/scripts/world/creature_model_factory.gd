extends RefCounted

## Shared low-poly catalogue for the 16 original species.
## Models are lightweight, species-specific mesh assemblies with reusable animation rigs.

static func create_model(species_id: String, elements: Array = []) -> Node3D:
	var model := Node3D.new()
	model.name = "CreatureModel"
	model.set_meta("species_id", species_id)
	var p := _palette(species_id, elements)
	var rig := Node3D.new()
	rig.name = "Rig"
	model.add_child(rig)
	var body := Node3D.new()
	body.name = "BodyPivot"
	rig.add_child(body)
	var head := _pivot(body, "HeadPivot", Vector3(0.0, 0.82, 0.18))
	var tail := _pivot(body, "TailPivot", Vector3(0.0, 0.42, -0.38))
	var left_wing := _pivot(body, "LeftWingPivot", Vector3(-0.34, 0.62, 0.0))
	var right_wing := _pivot(body, "RightWingPivot", Vector3(0.34, 0.62, 0.0))
	var left_leg := _pivot(body, "LeftLegPivot", Vector3(-0.20, 0.18, 0.02))
	var right_leg := _pivot(body, "RightLegPivot", Vector3(0.20, 0.18, 0.02))
	_build_species(species_id, body, head, tail, left_wing, right_wing, left_leg, right_leg, p)
	_add_animation_rig(model)
	return model


static func play_model(model: Node3D, state: String) -> void:
	if not is_instance_valid(model):
		return
	var player := model.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if player == null:
		return
	var animation_name := "creature/%s" % state
	if not player.has_animation(animation_name):
		animation_name = "creature/idle"
	if str(player.current_animation) == animation_name and player.is_playing():
		return
	player.play(animation_name)


static func _build_species(id: String, body: Node3D, head: Node3D, tail: Node3D, left_wing: Node3D, right_wing: Node3D, left_leg: Node3D, right_leg: Node3D, p: Dictionary) -> void:
	var base := _material(p["base"])
	var dark := _material(p["dark"])
	var light := _material(p["light"])
	var accent := _material(p["accent"], true)
	var white := _material(Color("#f4edda"))
	var pupil := _material(Color("#172320"))
	match id:
		"creature.mossbit":
			_add_sphere(body, 0.39, dark, Vector3(0,0.42,0), Vector3(1,0.82,1))
			_add_sphere(body, 0.34, base, Vector3(0,0.47,0.04), Vector3(1,0.82,0.94))
			_add_sphere(head, 0.24, light, Vector3(0,0,0.02))
			_add_eyes(head, white, pupil, 0.19, 0.18)
			_add_leaf(head, accent, Vector3(-0.20,0.24,-0.03), Vector3(0.34,0.09,0.15), -0.55)
			_add_leaf(head, accent, Vector3(0.20,0.24,-0.03), Vector3(0.34,0.09,0.15), 0.55)
			_add_leaf(head, light, Vector3(0,0.34,-0.02), Vector3(0.16,0.08,0.36), 0)
			_add_sphere(tail, 0.13, accent, Vector3(0,0,-0.27))
		"creature.pebblit":
			_add_sphere(body, 0.42, dark, Vector3(0,0.43,0), Vector3(1.15,0.83,1))
			_add_box(body, Vector3(0.66,0.31,0.62), base, Vector3(0,0.66,-0.02))
			_add_sphere(head, 0.23, light, Vector3(0,0,0.07), Vector3(1,0.84,0.85))
			_add_eyes(head, white, pupil, 0.17, 0.15)
			_add_cone(body, 0.16, 0.36, accent, Vector3(-0.26,0.87,-0.03), Vector3(0,0,0.72))
			_add_cone(body, 0.14, 0.30, light, Vector3(0.25,0.84,-0.06), Vector3(0,0,-0.64))
			_add_sphere(tail, 0.17, dark, Vector3(0,0,-0.22))
		"creature.breezlet":
			_add_capsule(body, 0.23, 0.95, base, Vector3(0,0.48,0), Vector3(0.78,0.72,1))
			_add_sphere(head, 0.22, light, Vector3(0,0,0.07))
			_add_eyes(head, white, pupil, 0.16, 0.16)
			_add_leaf(left_wing, accent, Vector3(-0.27,0,0), Vector3(0.48,0.08,0.25), -0.18)
			_add_leaf(right_wing, accent, Vector3(0.27,0,0), Vector3(0.48,0.08,0.25), 0.18)
			_add_leaf(left_wing, light, Vector3(-0.48,-0.04,-0.10), Vector3(0.30,0.06,0.17), -0.36)
			_add_leaf(right_wing, light, Vector3(0.48,-0.04,-0.10), Vector3(0.30,0.06,0.17), 0.36)
			_add_cone(tail, 0.11, 0.48, accent, Vector3(0,0,-0.23), Vector3(PI*0.5,0,0))
		"creature.ripplet":
			_add_sphere(body, 0.39, base, Vector3(0,0.48,-0.03), Vector3(0.82,0.64,1.65))
			_add_sphere(body, 0.23, light, Vector3(0,0.67,0.40), Vector3(0.80,0.80,0.78))
			_add_eyes(body, white, pupil, 0.18, 0.78)
			_add_leaf(left_wing, accent, Vector3(-0.27,0,0), Vector3(0.24,0.06,0.42), -0.40)
			_add_leaf(right_wing, accent, Vector3(0.27,0,0), Vector3(0.24,0.06,0.42), 0.40)
			_add_leaf(tail, light, Vector3(0,0,-0.30), Vector3(0.30,0.08,0.42), 0)
			_add_sphere(body, 0.06, accent, Vector3(0,1.05,-0.10))
		"creature.cindercub":
			_add_capsule(body, 0.28, 1.02, base, Vector3(0,0.42,-0.06), Vector3(1,0.78,1.35))
			_add_sphere(head, 0.29, light, Vector3(0,0,0.12))
			_add_eyes(head, white, pupil, 0.22, 0.20)
			_add_cone(head, 0.14, 0.38, dark, Vector3(-0.18,0.24,-0.03), Vector3(0,0,-0.25))
			_add_cone(head, 0.14, 0.38, dark, Vector3(0.18,0.24,-0.03), Vector3(0,0,0.25))
			_add_cone(tail, 0.17, 0.55, accent, Vector3(0,0,-0.30), Vector3(PI*0.5,0,0))
			_add_sphere(tail, 0.15, light, Vector3(0,0,-0.56))
			_add_capsule(left_leg, 0.10, 0.36, dark, Vector3(0,-0.11,0))
			_add_capsule(right_leg, 0.10, 0.36, dark, Vector3(0,-0.11,0))
		"creature.thornling":
			_add_sphere(body, 0.43, base, Vector3(0,0.44,0), Vector3(1,0.90,1.12))
			_add_sphere(head, 0.26, light, Vector3(0,0,0.10))
			_add_eyes(head, white, pupil, 0.19, 0.19)
			for index in range(7):
				var side := -1.0 if index % 2 == 0 else 1.0
				var z := -0.28 + float(index / 2) * 0.17
				_add_cone(body, 0.10, 0.38, accent, Vector3(side * (0.25 if index < 2 else 0.31),0.77+float(index%3)*0.08,z), Vector3(0,0,-side*0.72))
			_add_leaf(tail, dark, Vector3(0,0,-0.25), Vector3(0.20,0.12,0.36), 0)
		"creature.fernling":
			_add_capsule(body, 0.24, 1.10, dark, Vector3(0,0.58,0), Vector3(0.88,1,0.92))
			_add_sphere(head, 0.23, base, Vector3(0,0,0.08))
			_add_eyes(head, white, pupil, 0.17, 0.17)
			_add_leaf(head, accent, Vector3(-0.24,0.24,-0.02), Vector3(0.36,0.08,0.18), -0.48)
			_add_leaf(head, accent, Vector3(0.24,0.24,-0.02), Vector3(0.36,0.08,0.18), 0.48)
			_add_leaf(head, light, Vector3(0,0.32,-0.08), Vector3(0.18,0.08,0.40), 0)
			_add_sphere(body, 0.11, accent, Vector3(0,0.73,-0.12))
		"creature.flintmole":
			_add_sphere(body, 0.43, dark, Vector3(0,0.40,0), Vector3(1.18,0.73,1.18))
			_add_box(body, Vector3(0.72,0.28,0.66), light, Vector3(0,0.67,-0.10))
			_add_sphere(head, 0.25, base, Vector3(0,0,0.15), Vector3(1,0.75,1.1))
			_add_sphere(head, 0.16, accent, Vector3(0,-0.07,0.34))
			_add_eyes(head, white, pupil, 0.19, 0.18)
			_add_cone(body, 0.13, 0.27, accent, Vector3(-0.28,0.76,-0.18), Vector3(0,0,0.68))
			_add_cone(body, 0.13, 0.27, accent, Vector3(0.28,0.76,-0.18), Vector3(0,0,-0.68))
			_add_capsule(left_leg, 0.11, 0.34, dark, Vector3(0,-0.10,0))
			_add_capsule(right_leg, 0.11, 0.34, dark, Vector3(0,-0.10,0))
		"creature.cloudpup":
			_add_sphere(body, 0.40, light, Vector3(0,0.52,-0.02), Vector3(1.12,0.86,1))
			for puff in [Vector3(-0.28,0.72,-0.12),Vector3(0.28,0.72,-0.12),Vector3(0,0.90,-0.06)]:
				_add_sphere(body, 0.23, base, puff)
			_add_sphere(head, 0.24, base, Vector3(0,0,0.10))
			_add_eyes(head, white, pupil, 0.18, 0.17)
			_add_leaf(left_wing, light, Vector3(-0.23,0,0), Vector3(0.28,0.15,0.22), -0.35)
			_add_leaf(right_wing, light, Vector3(0.23,0,0), Vector3(0.28,0.15,0.22), 0.35)
			_add_sphere(tail, 0.19, accent, Vector3(0,0.06,-0.25))
		"creature.bogbud":
			_add_sphere(body, 0.45, dark, Vector3(0,0.44,0), Vector3(1.12,0.78,1.10))
			_add_sphere(body, 0.36, base, Vector3(0,0.56,0.08), Vector3(1,0.80,1))
			_add_sphere(head, 0.25, light, Vector3(0,0,0.10))
			_add_eyes(head, white, pupil, 0.20, 0.18)
			_add_leaf(head, accent, Vector3(-0.32,0.20,-0.04), Vector3(0.42,0.08,0.26), -0.65)
			_add_leaf(head, accent, Vector3(0.32,0.20,-0.04), Vector3(0.42,0.08,0.26), 0.65)
			_add_sphere(head, 0.10, accent, Vector3(0,0.33,-0.02))
			_add_sphere(tail, 0.15, light, Vector3(0,0.02,-0.22))
		"creature.cragora":
			_add_capsule(body, 0.42, 1.22, dark, Vector3(0,0.48,-0.02), Vector3(1.55,0.92,1))
			_add_box(body, Vector3(1.05,0.46,0.92), base, Vector3(0,0.82,-0.05))
			_add_sphere(head, 0.30, light, Vector3(0,0,0.18))
			_add_eyes(head, white, pupil, 0.22, 0.18)
			_add_cone(head, 0.22, 0.62, accent, Vector3(-0.23,0.18,-0.02), Vector3(0,0,-0.60))
			_add_cone(head, 0.22, 0.62, accent, Vector3(0.23,0.18,-0.02), Vector3(0,0,0.60))
			_add_capsule(left_leg, 0.14, 0.52, dark, Vector3(0,-0.12,-0.06))
			_add_capsule(right_leg, 0.14, 0.52, dark, Vector3(0,-0.12,-0.06))
			_add_box(tail, Vector3(0.26,0.24,0.50), light, Vector3(0,0,-0.24))
		"creature.elderbloom":
			_add_cylinder(body, 0.25, 1.25, dark, Vector3(0,0.65,0))
			_add_sphere(body, 0.35, base, Vector3(0,1.20,-0.02), Vector3(1.35,0.76,1))
			_add_sphere(head, 0.25, light, Vector3(0,0,0.13))
			_add_eyes(head, white, pupil, 0.17, 0.17)
			for index in range(5):
				var angle := TAU * float(index) / 5.0
				_add_leaf(body, accent, Vector3(cos(angle)*0.43,1.34+sin(angle)*0.12,sin(angle)*0.35), Vector3(0.36,0.09,0.16), -angle*0.35)
			_add_sphere(body, 0.14, accent, Vector3(0,1.62,0))
			_add_capsule(left_leg, 0.11, 0.38, dark, Vector3(0,-0.10,0))
			_add_capsule(right_leg, 0.11, 0.38, dark, Vector3(0,-0.10,0))
		"creature.gloamroot":
			_add_sphere(body, 0.42, dark, Vector3(0,0.45,-0.02), Vector3(1.18,0.72,1.25))
			_add_sphere(body, 0.28, base, Vector3(0,0.72,0.06))
			_add_sphere(head, 0.22, light, Vector3(0,0,0.13))
			_add_eyes(head, white, pupil, 0.16, 0.16)
			for side in [-1.0,1.0]:
				_add_capsule(body, 0.07, 0.72, accent, Vector3(side*0.48,0.42,-0.10), Vector3(0.75,1,1))
				_add_sphere(body, 0.11, accent, Vector3(side*0.55,0.84,-0.12))
			_add_sphere(tail, 0.18, accent, Vector3(0,0.18,-0.34))
			_add_sphere(tail, 0.10, light, Vector3(0,0.20,-0.47))
		"creature.lanternay":
			_add_sphere(body, 0.34, base, Vector3(0,0.48,0), Vector3(0.90,0.55,1.35))
			_add_leaf(left_wing, accent, Vector3(-0.46,0,-0.03), Vector3(0.82,0.07,0.38), -0.16)
			_add_leaf(right_wing, accent, Vector3(0.46,0,-0.03), Vector3(0.82,0.07,0.38), 0.16)
			_add_sphere(head, 0.20, light, Vector3(0,0,0.18))
			_add_eyes(head, white, pupil, 0.14, 0.15)
			_add_sphere(body, 0.18, accent, Vector3(0,0.18,0.48))
			_add_sphere(tail, 0.11, light, Vector3(0,-0.08,-0.35), Vector3(0.75,1.2,1.5))
		"creature.mirehorn":
			_add_capsule(body, 0.40, 1.18, dark, Vector3(0,0.48,-0.03), Vector3(1.35,0.92,1.10))
			_add_box(body, Vector3(0.92,0.42,0.90), base, Vector3(0,0.76,-0.08))
			_add_sphere(head, 0.31, light, Vector3(0,0,0.14))
			_add_eyes(head, white, pupil, 0.22, 0.18)
			_add_cone(head, 0.20, 0.62, accent, Vector3(-0.23,0.16,0.02), Vector3(0,0,-0.66))
			_add_cone(head, 0.20, 0.62, accent, Vector3(0.23,0.16,0.02), Vector3(0,0,0.66))
			_add_capsule(left_leg, 0.14, 0.54, dark, Vector3(0,-0.12,0))
			_add_capsule(right_leg, 0.14, 0.54, dark, Vector3(0,-0.12,0))
			_add_sphere(tail, 0.13, accent, Vector3(0,0,-0.28))
		"creature.zephyroo":
			_add_capsule(body, 0.25, 1.08, base, Vector3(0,0.60,-0.02), Vector3(0.90,1.1,0.92))
			_add_sphere(head, 0.23, light, Vector3(0,0,0.12))
			_add_eyes(head, white, pupil, 0.17, 0.17)
			_add_cone(head, 0.11, 0.75, accent, Vector3(-0.15,0.42,-0.03), Vector3(0,0,-0.12))
			_add_cone(head, 0.11, 0.75, accent, Vector3(0.15,0.42,-0.03), Vector3(0,0,0.12))
			_add_capsule(left_leg, 0.12, 0.50, dark, Vector3(0,-0.12,0.02))
			_add_capsule(right_leg, 0.12, 0.50, dark, Vector3(0,-0.12,0.02))
			_add_leaf(tail, accent, Vector3(0,0,-0.44), Vector3(0.12,0.08,0.62), 0.45)
			_add_leaf(body, accent, Vector3(0,1.04,-0.18), Vector3(0.10,0.08,0.48), 0)
		_:
			_add_sphere(body, 0.40, base, Vector3(0,0.46,0))
			_add_sphere(head, 0.24, light, Vector3(0,0,0.10))
			_add_eyes(head, white, pupil, 0.18, 0.16)


static func _palette(id: String, elements: Array) -> Dictionary:
	var palettes := {
		"creature.mossbit":[Color("#6b9b52"),Color("#35583d"),Color("#a8c96e"),Color("#d1df8d")],
		"creature.pebblit":[Color("#9a9d8b"),Color("#4e5e5d"),Color("#c6c7ad"),Color("#e4c78b")],
		"creature.breezlet":[Color("#75a9c5"),Color("#355f7a"),Color("#c2e0d9"),Color("#e9e9bd")],
		"creature.ripplet":[Color("#3c9baa"),Color("#24536b"),Color("#a2e3d9"),Color("#e5f3d0")],
		"creature.cindercub":[Color("#ce7047"),Color("#743b2c"),Color("#f1ac69"),Color("#ffd58a")],
		"creature.thornling":[Color("#47794b"),Color("#254536"),Color("#8fbf66"),Color("#c8d78a")],
		"creature.fernling":[Color("#56845b"),Color("#29483c"),Color("#a6c58a"),Color("#d2df9e")],
		"creature.flintmole":[Color("#8c938b"),Color("#4c5556"),Color("#bbc0b0"),Color("#d5aa72")],
		"creature.cloudpup":[Color("#b8d2d1"),Color("#658a9c"),Color("#e9eee1"),Color("#e6d9a6")],
		"creature.bogbud":[Color("#609e82"),Color("#31594c"),Color("#a4c99c"),Color("#d1df83")],
		"creature.cragora":[Color("#8b9b90"),Color("#455652"),Color("#b5baa7"),Color("#d3ae7c")],
		"creature.elderbloom":[Color("#63885a"),Color("#344f3c"),Color("#b1c58a"),Color("#e1c47b")],
		"creature.gloamroot":[Color("#436d5c"),Color("#1d3c3b"),Color("#83b89a"),Color("#b6e2a0")],
		"creature.lanternay":[Color("#719ab0"),Color("#34566b"),Color("#c7d9d4"),Color("#f3c77a")],
		"creature.mirehorn":[Color("#777f70"),Color("#424e47"),Color("#b0b59b"),Color("#d0c28d")],
		"creature.zephyroo":[Color("#719fbd"),Color("#3d617a"),Color("#c7e0d9"),Color("#e8d58e")]
	}
	if palettes.has(id):
		var colors: Array = palettes[id]
		return {"base":colors[0],"dark":colors[1],"light":colors[2],"accent":colors[3]}
	var element := str(elements[0]) if not elements.is_empty() else "grove"
	match element:
		"stone": return {"base":Color("#9ca79a"),"dark":Color("#59645f"),"light":Color("#d5dac3"),"accent":Color("#d7b986")}
		"wind": return {"base":Color("#83b6c8"),"dark":Color("#416f89"),"light":Color("#d0e7dc"),"accent":Color("#e5dca9")}
		"tide": return {"base":Color("#55aab7"),"dark":Color("#235f76"),"light":Color("#c1e9df"),"accent":Color("#c7ddaa")}
		"ember": return {"base":Color("#dc7646"),"dark":Color("#8b4329"),"light":Color("#ffd18a"),"accent":Color("#f8b25f")}
		_: return {"base":Color("#63a36b"),"dark":Color("#28553b"),"light":Color("#c6e19a"),"accent":Color("#d2df8d")}


static func _add_animation_rig(model: Node3D) -> void:
	var library := AnimationLibrary.new()
	library.add_animation("idle", _make_animation(2.4, true, [
		{"path":"Rig/BodyPivot:position","keys":[[0.0,Vector3.ZERO],[0.6,Vector3(0,0.055,0)],[1.2,Vector3.ZERO],[1.8,Vector3(0,0.045,0)],[2.4,Vector3.ZERO]]},
		{"path":"Rig/BodyPivot:rotation","keys":[[0.0,Vector3.ZERO],[0.6,Vector3(0,0,0.025)],[1.2,Vector3.ZERO],[1.8,Vector3(0,0,-0.025)],[2.4,Vector3.ZERO]]},
		{"path":"Rig/BodyPivot/HeadPivot:rotation","keys":[[0.0,Vector3.ZERO],[0.8,Vector3(0,0,0.035)],[1.6,Vector3(0,0,-0.035)],[2.4,Vector3.ZERO]]},
		{"path":"Rig/BodyPivot/TailPivot:rotation","keys":[[0.0,Vector3.ZERO],[0.6,Vector3(0,0,0.15)],[1.2,Vector3.ZERO],[1.8,Vector3(0,0,-0.15)],[2.4,Vector3.ZERO]]},
		{"path":"Rig/BodyPivot/LeftWingPivot:rotation","keys":[[0.0,Vector3.ZERO],[0.6,Vector3(0,0,-0.08)],[1.2,Vector3.ZERO],[1.8,Vector3(0,0,-0.08)],[2.4,Vector3.ZERO]]},
		{"path":"Rig/BodyPivot/RightWingPivot:rotation","keys":[[0.0,Vector3.ZERO],[0.6,Vector3(0,0,0.08)],[1.2,Vector3.ZERO],[1.8,Vector3(0,0,0.08)],[2.4,Vector3.ZERO]]}
	]))
	library.add_animation("walk", _make_animation(0.72, true, [
		{"path":"Rig/BodyPivot:position","keys":[[0.0,Vector3.ZERO],[0.18,Vector3(0,0.10,0)],[0.36,Vector3.ZERO],[0.54,Vector3(0,0.10,0)],[0.72,Vector3.ZERO]]},
		{"path":"Rig/BodyPivot/LeftLegPivot:rotation","keys":[[0.0,Vector3(-0.52,0,0)],[0.18,Vector3.ZERO],[0.36,Vector3(0.52,0,0)],[0.54,Vector3.ZERO],[0.72,Vector3(-0.52,0,0)]]},
		{"path":"Rig/BodyPivot/RightLegPivot:rotation","keys":[[0.0,Vector3(0.52,0,0)],[0.18,Vector3.ZERO],[0.36,Vector3(-0.52,0,0)],[0.54,Vector3.ZERO],[0.72,Vector3(0.52,0,0)]]},
		{"path":"Rig/BodyPivot/TailPivot:rotation","keys":[[0.0,Vector3(0,0,-0.18)],[0.36,Vector3(0,0,0.18)],[0.72,Vector3(0,0,-0.18)]]},
		{"path":"Rig/BodyPivot/LeftWingPivot:rotation","keys":[[0.0,Vector3(0,0,-0.28)],[0.36,Vector3(0,0,0.18)],[0.72,Vector3(0,0,-0.28)]]},
		{"path":"Rig/BodyPivot/RightWingPivot:rotation","keys":[[0.0,Vector3(0,0,0.28)],[0.36,Vector3(0,0,-0.18)],[0.72,Vector3(0,0,0.28)]]}
	]))
	library.add_animation("attack", _make_animation(0.52, false, [
		{"path":"Rig/BodyPivot:position","keys":[[0.0,Vector3.ZERO],[0.16,Vector3(0,0.08,0.36)],[0.32,Vector3(0,0.03,0.16)],[0.52,Vector3.ZERO]]},
		{"path":"Rig/BodyPivot:rotation","keys":[[0.0,Vector3.ZERO],[0.16,Vector3(-0.12,0,0)],[0.32,Vector3(0.08,0,0)],[0.52,Vector3.ZERO]]}
	]))
	library.add_animation("hit", _make_animation(0.34, false, [
		{"path":"Rig/BodyPivot:position","keys":[[0.0,Vector3.ZERO],[0.08,Vector3(0,0.05,-0.10)],[0.20,Vector3(0,0,0.04)],[0.34,Vector3.ZERO]]},
		{"path":"Rig/BodyPivot:rotation","keys":[[0.0,Vector3.ZERO],[0.08,Vector3(0,0,0.30)],[0.20,Vector3(0,0,-0.14)],[0.34,Vector3.ZERO]]}
	]))
	library.add_animation("faint", _make_animation(0.90, false, [
		{"path":"Rig/BodyPivot:position","keys":[[0.0,Vector3.ZERO],[0.35,Vector3(0,0.10,0)],[0.78,Vector3(0,-0.18,0)],[0.90,Vector3(0,-0.18,0)]]},
		{"path":"Rig/BodyPivot:rotation","keys":[[0.0,Vector3.ZERO],[0.35,Vector3(0,0,0.18)],[0.78,Vector3(0,0,1.42)],[0.90,Vector3(0,0,1.42)]]}
	]))
	var animation_player := AnimationPlayer.new()
	animation_player.name = "AnimationPlayer"
	animation_player.root_node = NodePath("..")
	animation_player.add_animation_library("creature", library)
	model.add_child(animation_player)
	animation_player.animation_finished.connect(func(animation_name: StringName) -> void:
		var finished_name := str(animation_name)
		if finished_name != "creature/idle" and finished_name != "creature/walk":
			animation_player.play("creature/idle")
	)
	animation_player.play("creature/idle")


static func _make_animation(duration: float, looping: bool, tracks: Array) -> Animation:
	var animation := Animation.new()
	animation.length = duration
	animation.loop_mode = Animation.LOOP_LINEAR if looping else Animation.LOOP_NONE
	for track_data in tracks:
		var track := animation.add_track(Animation.TYPE_VALUE)
		animation.track_set_path(track, NodePath(str(track_data["path"])))
		animation.track_set_interpolation_type(track, Animation.INTERPOLATION_CUBIC)
		for key_data in track_data["keys"]:
			animation.track_insert_key(track, float(key_data[0]), key_data[1])
	return animation


static func _pivot(parent: Node3D, node_name: String, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	node.position = at
	parent.add_child(node)
	return node


static func _add_eyes(parent: Node3D, eye_white: Material, pupil: Material, spacing: float, height: float) -> void:
	for side in [-1.0,1.0]:
		_add_sphere(parent, 0.072, eye_white, Vector3(side*spacing*0.5,height,0.22), Vector3(0.90,1,0.55))
		_add_sphere(parent, 0.036, pupil, Vector3(side*spacing*0.5+0.012,height,0.263))


static func _add_leaf(parent: Node3D, material: Material, at: Vector3, dimensions: Vector3, tilt: float) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = dimensions
	instance.rotation.z = tilt
	parent.add_child(instance)
	return instance


static func _add_sphere(parent: Node3D, radius: float, material: Material, at: Vector3, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius*2.0
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = scale_value
	parent.add_child(instance)
	return instance


static func _add_cone(parent: Node3D, radius: float, height: float, material: Material, at: Vector3, rotation_value: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.015
	mesh.bottom_radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.rotation = rotation_value
	parent.add_child(instance)
	return instance


static func _add_box(parent: Node3D, dimensions: Vector3, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


static func _add_capsule(parent: Node3D, radius: float, height: float, material: Material, at: Vector3, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = scale_value
	parent.add_child(instance)
	return instance


static func _add_cylinder(parent: Node3D, radius: float, height: float, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


static func _material(color: Color, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 0.55
	return material
