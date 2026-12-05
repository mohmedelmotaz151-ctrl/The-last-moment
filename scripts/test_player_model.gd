extends SceneTree

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var player = load("res://scripts/player.gd").new()
	root.add_child(player)
	await process_frame
	if player.imported_actor_model == null or not player.imported_actor_model.visible:
		push_error("Imported player is missing or hidden")
		quit(1)
		return
	var skeleton := _find_skeleton(player.imported_actor_model)
	if skeleton == null or skeleton.get_bone_count() == 0:
		push_error("Imported player has no skeleton")
		quit(1)
		return
	print("Player skeleton bones: ", skeleton.get_bone_count())
	for i in skeleton.get_bone_count():
		print("Bone: ", skeleton.get_bone_name(i))
	if player.imported_animation_player != null:
		print("Player clips: ", player.imported_animation_player.get_animation_list())
	player._play_actor_animation("idle")
	player._play_actor_animation("walk")
	player._play_actor_animation("run")
	await process_frame
	print("PLAYER_SMOKE_TEST_OK")
	quit(0)

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null
