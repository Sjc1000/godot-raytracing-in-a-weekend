extends Control

@onready var hide_timer: Timer = %HideTimer


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if not visible:
			show_ui()
		hide_timer.start()


func hide_ui() -> void:
	hide()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func show_ui() -> void:
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_hide_timer_timeout() -> void:
	hide_ui()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		hide()
