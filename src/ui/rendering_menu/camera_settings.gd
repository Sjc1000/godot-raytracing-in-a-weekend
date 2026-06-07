extends PanelContainer
class_name CameraSettingsContainer


@export var settings: CameraSettings

@onready var exposure_edit: SpinBox = %ExposureEdit
@onready var gamma_edit: SpinBox = %GammaEdit


func populate() -> void:
	print("populate settings")
	exposure_edit.value = settings.exposure
	gamma_edit.value = settings.gamma


func _on_exposure_edit_value_changed(value: float) -> void:
	settings.exposure = value


func _on_gamma_edit_value_changed(value: float) -> void:
	settings.gamma = value
