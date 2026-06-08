extends Button
class_name SceneSelection


@export var scene: PackedScene
@onready var name_label: Label = %NameLabel


func _ready() -> void:
	populate()


func populate() -> void:
	var scene_name: String = scene.resource_path.get_file()
	var ext: String = "." + scene.resource_path.get_extension()
	name_label.text = scene_name.trim_suffix(ext)
