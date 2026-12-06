extends Node3D

var player: CharacterBody3D
var stamina := 100.0
var hunger := 100.0
var thirst := 100.0
var health := 100.0
var wood := 0
var stone := 0
var campfire_built := false
var rain_timer := 0.0
var rain_on := false
var game_over := false

var ui: Control
var yaw := 0.0
var pitch := 0.0

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_build_world()
	_build_player()
	_build_ui()
	_build_targets()

func _build_world():
	$Sun.light_energy = 1.1
	$WorldEnvironment.environment.background_mode = Environment.BG_COLOR
	$WorldEnvironment.environment.background_color = Color(0.34, 0.58, 0.68)
	$WorldEnvironment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	$WorldEnvironment.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC

	_add_ground()
	_add_trees()
	_add_rocks()
	_add_huts()

func _add_ground():
	var ground := StaticBody3D.new()
	var mesh := MeshInstance3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(120, 1, 120)
	shape.shape = box
	var cube := BoxMesh.new()
	cube.size = Vector3(120, 1, 120)
	mesh.mesh = cube
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.38, 0.12)
	mesh.material_override = mat
	ground.position.y = -0.5
	ground.add_child(shape)
	ground.add_child(mesh)
	add_child(ground)

func _add_trees():
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for i in range(42):
		var x := rng.randf_range(-52, 52)
		var z := rng.randf_range(-52, 52)
		if Vector2(x, z).length() < 9:
			continue
		var tree := StaticBody3D.new()
		tree.position = Vector3(x, 0, z)

		var trunk := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.28
		cylinder.bottom_radius = 0.45
		cylinder.height = rng.randf_range(3.5, 5.5)
		trunk.mesh = cylinder
		trunk.position.y = cylinder.height * 0.5
		var trunk_mat := StandardMaterial3D.new()
		trunk_mat.albedo_color = Color(0.28, 0.16, 0.07)
		trunk.material_override = trunk_mat

		var leaves := MeshInstance3D.new()
		var leaf_mesh := CylinderMesh.new()
		leaf_mesh.top_radius = 0.1
		leaf_mesh.bottom_radius = 2.2
		leaf_mesh.height = 3.0
		leaves.mesh = leaf_mesh
		leaves.position.y = cylinder.height + 0.8
		var leaf_mat := StandardMaterial3D.new()
		leaf_mat.albedo_color = Color(rng.randf_range(0.05, 0.15), rng.randf_range(0.32, 0.52), rng.randf_range(0.05, 0.13))
		leaves.material_override = leaf_mat

		var collider := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.38
		capsule.height = cylinder.height
		collider.shape = capsule
		collider.position.y = cylinder.height * 0.5
		tree.add_child(trunk)
		tree.add_child(leaves)
		tree.add_child(collider)
		add_child(tree)

func _add_rocks():
	var rng := RandomNumberGenerator.new()
	rng.seed = 45
	for i in range(24):
		var rock := StaticBody3D.new()
		rock.position = Vector3(rng.randf_range(-42, 42), 0.3, rng.randf_range(-42, 42))
		var mesh := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = rng.randf_range(0.25, 0.7)
		sphere.height = sphere.radius * 1.5
		mesh.mesh = sphere
		mesh.scale = Vector3(1.2, 0.7, 1.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.35, 0.38, 0.34)
		mesh.material_override = mat
		rock.add_child(mesh)
		add_child(rock)

func _add_huts():
	for pos in [Vector3(-12, 0, -8), Vector3(18, 0, 12), Vector3(-20, 0, 24)]:
		var hut := StaticBody3D.new()
		hut.position = pos
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(4, 2.5, 4)
		mesh.mesh = box
		mesh.position.y = 1.25
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.42, 0.29, 0.12)
		mesh.material_override = mat
		hut.add_child(mesh)
		add_child(hut)

func _build_player():
	player = CharacterBody3D.new()
	player.position = Vector3(0, 1.1, 10)
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.4
	collider.shape = capsule
	player.add_child(collider)
	var camera := Camera3D.new()
	camera.current = true
	camera.position.y = 0.65
	camera.fov = 75
	player.add_child(camera)
	add_child(player)

func _build_targets():
	var names := ["Wood pile", "Stone patch", "Campfire site"]
	var positions := [Vector3(-6, 0.5, 5), Vector3(7, 0.5, 4), Vector3(0, 0.5, 0)]
	for i in range(3):
		var target := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.2, 0.6, 1.2)
		target.mesh = mesh
		target.position = positions[i]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = [Color.SADDLE_BROWN, Color.DIM_GRAY, Color.DARK_RED][i]
		target.material_override = mat
		target.set_meta("kind", names[i])
		add_child(target)

func _build_ui():
	ui = Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ui)

	var panel := PanelContainer.new()
	panel.position = Vector2(20, 20)
	panel.size = Vector2(280, 190)
	ui.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 10)
	panel.add_child(margin)
	var labels := VBoxContainer.new()
	margin.add_child(labels)

	for text in ["HEALTH", "HUNGER", "THIRST", "STAMINA", "WOOD", "STONE"]:
		var label := Label.new()
		label.name = text
		label.text = text + ": 100"
		labels.add_child(label)

	var help := Label.new()
	help.name = "HELP"
	help.text = "WASD move  •  Shift sprint  •  E collect  •  R rest  •  Esc mouse"
	help.position = Vector2(20, 650)
	help.size = Vector2(900, 40)
	ui.add_child(help)

	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.position = Vector2(620, 350)
	crosshair.size = Vector2(40, 40)
	ui.add_child(crosshair)

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * 0.002
		pitch -= event.relative.y * 0.002
		pitch = clamp(pitch, deg_to_rad(-89), deg_to_rad(89))
		player.rotation.y = yaw
		player.get_node("Camera3D").rotation.x = pitch
	if event is InputEventKey and event.pressed and event.keycode == KEY_E:
		_collect_nearby()
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		_rest()

func _collect_nearby():
	for target in get_children():
		if target is MeshInstance3D:
			var distance := player.position.distance_to(target.position)
			if distance < 3:
				match target.get_meta("kind"):
					"Wood pile":
						wood += 3
						target.position = Vector3(-15, 0.5, 20)
					"Stone patch":
						stone += 2
						target.position = Vector3(15, 0.5, -18)

func _rest():
	if player.position.distance_to(Vector3(0, 1, 0)) < 4:
		if not campfire_built and wood >= 3:
			wood -= 3
			campfire_built = true
			_get_label("HELP").text = "Campfire lit — rest to recover health"
		elif campfire_built:
			hunger = min(100, hunger + 8)
			hunger = min(100, hunger + 8)
			thirst = max(0, thirst - 4)
			health = min(100, health + 12)

func _process(delta):
	if game_over:
		return
	_move(delta)
	_update_survival(delta)
	_update_weather(delta)
	_update_ui()

func _move(delta):
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (player.transform.basis * Vector3(input.x, 0, input.y)).normalized()
	var sprinting := Input.is_physical_key_pressed(KEY_SHIFT) and stamina > 1
	var speed := 7.0 if sprinting else 4.2
	if direction:
		player.velocity.x = direction.x * speed
		player.velocity.z = direction.z * speed
		if sprinting:
			stamina = max(0, stamina - 18 * delta)
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, 12 * delta)
		player.velocity.z = move_toward(player.velocity.z, 0, 12 * delta)
		stamina = min(100, stamina + 8 * delta)
	if not player.is_on_floor():
		player.velocity.y -= 20 * delta
	else:
		player.velocity.y = 0
		if Input.is_physical_key_pressed(KEY_SPACE):
			player.velocity.y = 7
	player.move_and_slide()

func _update_survival(delta):
	hunger = max(0, hunger - 0.35 * delta)
	thirst = max(0, thirst - 0.55 * delta)
	if hunger < 20 or thirst < 15:
		health = max(0, health - 1.2 * delta)
	if health <= 0:
		game_over = true
		_get_label("HELP").text = "You did not survive — press Esc for mouse"

func _update_weather(delta):
	rain_timer += delta
	if rain_timer > 30:
		rain_timer = 0
		rain_on = not rain_on
	if rain_on:
		thirst = min(100, thirst + 0.3 * delta)

func _update_ui():
	_get_label("HEALTH").text = "HEALTH: %d" % health
	_get_label("HUNGER").text = "HUNGER: %d" % hunger
	_get_label("THIRST").text = "THIRST: %d" % thirst
	_get_label("STAMINA").text = "STAMINA: %d" % stamina
	_get_label("WOOD").text = "WOOD: %d" % wood
	_get_label("STONE").text = "STONE: %d" % stone

func _get_label(node_name: String) -> Label:
	return ui.get_node("PanelContainer/MarginContainer/VBoxContainer/" + node_name) if ui.find_child(node_name, true, false) and node_name != "HELP" else ui.find_child(node_name, true, false)
