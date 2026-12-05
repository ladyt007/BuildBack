class_name CharacterBuilder
extends RefCounted
## Builds the chunky low-poly people out of simple shapes. Characters face -Z.
## Hair style: 0 short, 1 long, 2 puffs, 3 curly, 4 none.


static func mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	return m


static func part(mesh: Mesh, color: Color, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat(color)
	mi.position = pos
	return mi


static func box(size: Vector3, color: Color, pos: Vector3) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return part(b, color, pos)


static func ball(radius: float, squash: float, color: Color, pos: Vector3) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0 * squash
	s.radial_segments = 8
	s.rings = 4
	return part(s, color, pos)


static func build_person(skin: Color, hair: Color, top: Color, bottom: Color,
		style: int = 0, skirt: bool = false, beard: bool = false) -> Node3D:
	var root := Node3D.new()

	var torso := CapsuleMesh.new()
	torso.radius = 0.28
	torso.height = 0.9
	torso.radial_segments = 8
	torso.rings = 2
	root.add_child(part(torso, top, Vector3(0, 1.05, 0)))

	if skirt:
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.2
		cyl.bottom_radius = 0.34
		cyl.height = 0.5
		cyl.radial_segments = 8
		cyl.rings = 1
		root.add_child(part(cyl, bottom, Vector3(0, 0.62, 0)))
		root.add_child(box(Vector3(0.14, 0.4, 0.16), skin, Vector3(-0.12, 0.2, 0)))
		root.add_child(box(Vector3(0.14, 0.4, 0.16), skin, Vector3(0.12, 0.2, 0)))
	else:
		root.add_child(box(Vector3(0.2, 0.65, 0.22), bottom, Vector3(-0.12, 0.33, 0)))
		root.add_child(box(Vector3(0.2, 0.65, 0.22), bottom, Vector3(0.12, 0.33, 0)))
	root.add_child(box(Vector3(0.14, 0.6, 0.16), skin, Vector3(-0.38, 1.05, 0)))
	root.add_child(box(Vector3(0.14, 0.6, 0.16), skin, Vector3(0.38, 1.05, 0)))

	root.add_child(ball(0.24, 1.0, skin, Vector3(0, 1.72, 0)))

	match style:
		0:
			root.add_child(ball(0.265, 0.72, hair, Vector3(0, 1.84, 0.03)))
		1:
			root.add_child(ball(0.265, 0.72, hair, Vector3(0, 1.84, 0.03)))
			root.add_child(box(Vector3(0.5, 0.62, 0.14), hair, Vector3(0, 1.58, 0.2)))
		2:
			root.add_child(ball(0.25, 0.7, hair, Vector3(0, 1.83, 0.03)))
			root.add_child(ball(0.13, 1.0, hair, Vector3(-0.24, 1.98, 0.03)))
			root.add_child(ball(0.13, 1.0, hair, Vector3(0.24, 1.98, 0.03)))
		3:
			root.add_child(ball(0.36, 1.0, hair, Vector3(0, 1.84, 0.1)))
		5:
			root.add_child(ball(0.265, 0.72, hair, Vector3(0, 1.84, 0.03)))
			for sp in [[-0.17, 0.0, 0.5], [0.0, -0.05, 0.0], [0.17, 0.0, -0.5], [-0.08, 0.12, 0.25], [0.08, 0.12, -0.25]]:
				var cone := CylinderMesh.new()
				cone.top_radius = 0.0
				cone.bottom_radius = 0.08
				cone.height = 0.32
				cone.radial_segments = 4
				cone.rings = 1
				var spike := part(cone, hair, Vector3(sp[0], 2.06, sp[1]))
				spike.rotation.z = sp[2]
				root.add_child(spike)
		_:
			pass

	if beard:
		root.add_child(box(Vector3(0.26, 0.14, 0.08), hair, Vector3(0, 1.57, -0.19)))

	var eye := Color("#1a1a1a")
	root.add_child(box(Vector3(0.06, 0.06, 0.04), eye, Vector3(-0.09, 1.74, -0.22)))
	root.add_child(box(Vector3(0.06, 0.06, 0.04), eye, Vector3(0.09, 1.74, -0.22)))
	return root


static func james() -> Node3D:
	var g: Dictionary = GameState.james
	return build_person(
		GameState.SKIN_TONES[g.skin], GameState.HAIR_COLORS[g.hair],
		GameState.CLOTHES[g.shirt], GameState.PANTS[g.pants],
		int(g.style), int(g.skirt) == 1, false)


static func mom() -> Node3D:
	var g: Dictionary = GameState.mom
	return build_person(
		GameState.SKIN_TONES[g.skin], GameState.HAIR_COLORS[g.hair],
		GameState.CLOTHES[g.outfit], GameState.PANTS[g.pants],
		int(g.style), int(g.skirt) == 1, int(g.beard) == 1)
