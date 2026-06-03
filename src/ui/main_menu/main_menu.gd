extends PanelContainer
class_name MainMenu


signal selected_scene(selection: SceneSelection)
signal load_selected()


@export var scenes: Array[PackedScene]
@export var scene_ui: PackedScene

@onready var scene_list: VBoxContainer = %SceneList
@onready var game_scene_texture: TextureRect = %GameSceneTexture


var game_viewport: Viewport:
	set(viewport):
		game_viewport = viewport
		game_scene_texture.texture = viewport.get_texture()


func _ready() -> void:
	populate()


func populate() -> void:
	for scene: PackedScene in scenes:
		var selection: SceneSelection = scene_ui.instantiate()
		selection.scene = scene
		selection.pressed.connect(_on_selection_pressed.bind(selection))
		scene_list.add_child(selection)


func _on_selection_pressed(selection: SceneSelection) -> void:
	selected_scene.emit(selection)


func _on_load_scene_pressed() -> void:
	load_selected.emit()
