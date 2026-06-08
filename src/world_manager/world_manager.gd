extends Node3D
class_name WorldManager

@export var game_viewport: Viewport
@export var render_world: RenderWorld
@export var ui: Ui


var world_enabled := false:
	set(new):
		world_enabled = new
		update_world()


var loaded_scene: Node3D


func _ready() -> void:
	loaded_scene = game_viewport.get_child(0)


func select_scene(scene: PackedScene) -> void:
	if loaded_scene:
		loaded_scene.queue_free()
		await get_tree().process_frame
	
	var instance: Node3D = scene.instantiate()
	var scene_name: String = scene.resource_path.get_file()
	var ext: String = "." + scene.resource_path.get_extension()
	instance.name = scene_name.trim_suffix(ext)
	
	game_viewport.add_child(instance)
	loaded_scene = instance


func load_scene() -> void:
	render_world.load_world(loaded_scene)


func update_world() -> void:
	if world_enabled:
		enable_game_world()
	else:
		disable_game_world()


func enable_game_world() -> void:
	ui.hide()
	game_viewport.process_mode = Node.PROCESS_MODE_INHERIT
	ui.process_mode = Node.PROCESS_MODE_DISABLED


func disable_game_world() -> void:
	ui.show()
	game_viewport.process_mode = Node.PROCESS_MODE_DISABLED
	ui.process_mode = Node.PROCESS_MODE_INHERIT


func screenshot() -> void:
	var scene := loaded_scene
	var img := render_world.render_viewport.get_texture().get_image()
	var path := "screenshots/%s" % [scene.name]
	
	var user_data := DirAccess.open("user://")
	if not user_data.dir_exists(path):
		user_data.make_dir_recursive(path)
	
	var dt := Time.get_datetime_dict_from_system()
	var screenshot_name := "%02d %02d %02d %02d:%02d:%02d" % [dt["year"], dt["month"], dt["day"], dt["hour"], dt["minute"], dt["second"]]
	
	img.save_png("user://%s/%s.png" % [path, screenshot_name])
