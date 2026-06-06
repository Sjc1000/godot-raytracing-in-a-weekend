extends Node
class_name State

signal state_change_request(new_state: State)


func enter() -> void:
	pass

func exit() -> void:
	pass

func unhandled_input(event: InputEvent) -> void:
	pass

#func update(delta: float) -> void:
	#pass
#
#func physics_update(delta: float) -> void:
	#pass
