extends Node3D
class_name LastExitSudanLandmarks

# Stylised, lightweight 3D landmarks inspired by Khartoum-area places.
# These are original placeholder meshes, not surveyed or photogrammetric replicas.

func _ready() -> void:
	_build_fateh_tower()
	_build_nile_and_tuti()
	_build_blue_nile_bridge()
	_build_omdurman_market()

func _material(color: Color, roughness := 0.82) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _box(parent: Node3D, node_name: String, position_value: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.position = position_value
	node.material_override = _material(color)
	parent.add_child(node)
	return node

func _cylinder(parent: Node3D, node_name: String, position_value: Vector3, top_radius: float, bottom_radius: float, height_value: float, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height_value
	node.mesh = mesh
	node.position = position_value
	node.material_override = _material(color)
	parent.add_child(node)
	return node

func _label(parent: Node3D, caption: String, position_value: Vector3) -> void:
	var label := Label3D.new()
	label.text = caption
	label.position = position_value
	label.font_size = 38
	label.modulate = Color(1.0, 0.93, 0.78)
	label.outline_size = 8
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(label)

func _build_fateh_tower() -> void:
	var site := Node3D.new()
	site.name = "AlFatehTowerSite"
	site.position = Vector3(-94, 0, -78)
	add_child(site)
	_box(site, "TowerPodium", Vector3(0, 1.2, 0), Vector3(18, 2.4, 18), Color(0.67, 0.59, 0.46))
	_cylinder(site, "TowerShaft", Vector3(0, 17, 0), 4.2, 5.4, 29, Color(0.72, 0.68, 0.58))
	_cylinder(site, "TowerCrown", Vector3(0, 32.5, 0), 5.2, 4.2, 2.0, Color(0.84, 0.75, 0.58))
	_cylinder(site, "TowerTop", Vector3(0, 35.2, 0), 1.0, 1.0, 4.0, Color(0.45, 0.48, 0.48))
	for floor_index in range(5):
		var band_y := 6.0 + float(floor_index) * 5.2
		_cylinder(site, "FacadeBand_%d" % floor_index, Vector3(0, band_y, 0), 4.28, 4.28, 0.22, Color(0.34, 0.42, 0.43))
	_label(site, "برج الفاتح", Vector3(0, 39, 0))

func _build_nile_and_tuti() -> void:
	var site := Node3D.new()
	site.name = "TutiIslandAndNile"
	site.position = Vector3(78, 0, -80)
	add_child(site)
	var water_material := _material(Color(0.08, 0.29, 0.42), 0.28)
	var water := MeshInstance3D.new()
	water.name = "NileWater"
	var water_mesh := BoxMesh.new()
	water_mesh.size = Vector3(104, 0.28, 42)
	water.mesh = water_mesh
	water.position = Vector3(0, -0.08, 0)
	water.material_override = water_material
	site.add_child(water)
	# Green island form and a few low buildings and palms.
	_box(site, "TutiIslandGround", Vector3(0, 0.16, 0), Vector3(31, 0.5, 20), Color(0.35, 0.43, 0.23))
	for i in range(5):
		var x := -11.0 + float(i) * 5.5
		_box(site, "TutiHouse_%d" % i, Vector3(x, 1.6, 2.0), Vector3(4.2, 2.8, 4.0), Color(0.72, 0.61, 0.43))
		_box(site, "TutiRoof_%d" % i, Vector3(x, 3.15, 2.0), Vector3(4.5, 0.35, 4.3), Color(0.48, 0.25, 0.16))
	for i in range(4):
		var x := -12.0 + float(i) * 8.0
		_cylinder(site, "IslandPalmTrunk_%d" % i, Vector3(x, 3.0, -5.5), 0.16, 0.25, 5.5, Color(0.34, 0.22, 0.13))
		for frond in range(5):
			var angle := TAU * float(frond) / 5.0
			var leaf := _box(site, "IslandPalmLeaf", Vector3(x + cos(angle) * 1.0, 5.7, -5.5 + sin(angle) * 1.0), Vector3(0.22, 0.12, 2.1), Color(0.18, 0.35, 0.16))
			leaf.rotation.y = -angle
	_label(site, "جزيرة توتي", Vector3(-5, 7.5, 12))

func _build_blue_nile_bridge() -> void:
	var site := Node3D.new()
	site.name = "BlueNileBridge"
	site.position = Vector3(78, 0, -80)
	add_child(site)
	_box(site, "BridgeDeck", Vector3(0, 2.0, 23), Vector3(94, 1.1, 7), Color(0.48, 0.48, 0.43))
	for x in [-34.0, 34.0]:
		_box(site, "BridgePier", Vector3(x, 0.9, 23), Vector3(3.0, 4.5, 9.0), Color(0.58, 0.55, 0.48))
	for x in [-24.0, 24.0]:
		_box(site, "BridgePylon", Vector3(x, 9.0, 23), Vector3(1.8, 15.0, 1.8), Color(0.72, 0.68, 0.58))
		for cable_x in range(-3, 4):
			var cable := _box(site, "BridgeCable", Vector3(x + float(cable_x) * 3.0, 5.0, 23), Vector3(0.12, 8.0, 0.12), Color(0.78, 0.72, 0.6))
			cable.rotation.z = deg_to_rad(float(cable_x) * 5.0)
	_label(site, "جسر النيل الأزرق", Vector3(-10, 13, 29))

func _build_omdurman_market() -> void:
	var site := Node3D.new()
	site.name = "OmdurmanSouq"
	site.position = Vector3(-88, 0, 72)
	add_child(site)
	_box(site, "MarketSquare", Vector3(0, 0.08, 0), Vector3(42, 0.16, 28), Color(0.55, 0.43, 0.31))
	for row in range(2):
		for column in range(5):
			var x := -16.0 + float(column) * 8.0
			var z := -8.0 + float(row) * 16.0
			var shop_color := Color(0.68, 0.53, 0.37) if (row + column) % 2 == 0 else Color(0.59, 0.48, 0.39)
			_box(site, "SouqShop_%d_%d" % [row, column], Vector3(x, 2.0, z), Vector3(6.2, 4.0, 5.5), shop_color)
			_box(site, "SouqAwning_%d_%d" % [row, column], Vector3(x, 3.6, z + 3.0), Vector3(6.5, 0.45, 1.4), Color(0.55, 0.17, 0.12))
			_box(site, "SouqDoor_%d_%d" % [row, column], Vector3(x, 1.1, z + 2.78), Vector3(1.3, 2.2, 0.12), Color(0.25, 0.19, 0.13))
	_label(site, "سوق أم درمان", Vector3(-12, 7, -17))
