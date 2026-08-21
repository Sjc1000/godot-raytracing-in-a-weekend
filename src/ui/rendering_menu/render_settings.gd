extends PanelContainer
class_name RenderSettingsContainer


@export var settings: RenderSettings

@onready var max_bounces_edit: SpinBox = %MaxBouncesEdit
@onready var rays_per_pixel_edit: SpinBox = %RaysPerPixelEdit
@onready var filter_options: OptionButton = %FilterOptions


func populate() -> void:
	max_bounces_edit.value = settings.max_bounces
	rays_per_pixel_edit.value = settings.num_rays_per_pixel
	filter_options.selected = settings.filter


func _on_rays_per_pixel_edit_value_changed(value: float) -> void:
	settings.num_rays_per_pixel = int(value)
	#settings.emit_changed()


func _on_max_bounces_edit_value_changed(value: float) -> void:
	settings.max_bounces = int(value)
	#settings.emit_changed()


func _on_filter_options_item_selected(index: int) -> void:
	settings.filter = index as RenderSettings.RenderFilter
