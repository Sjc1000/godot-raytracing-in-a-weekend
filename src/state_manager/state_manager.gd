extends Node
class_name StateManager


@export var first_state: State


var active_state: State : 
	set(new_value):
		if active_state == new_value:
			push_error("%s attempted to enter already active state: %s, with new state: %s" % [name, active_state.name, new_value.name])
			return

		if active_state != null:
			active_state.exit()
		
		active_state = new_value
		active_state.enter()
		#print("%s entered state: %s" % [name, active_state])


func _ready() -> void:
	for i in get_children():
		if i is State:
			#print("%s found state: %s"  % [name, i.name])
			i.state_change_request.connect(on_state_change_request)
	active_state = first_state


func _unhandled_input(event: InputEvent) -> void:
	if active_state != null:
		active_state.unhandled_input(event)


#func _process(delta: float) -> void:
	#if active_state != null:
		#active_state.update(delta)
#
#func _physics_process(delta: float) -> void:
	#if active_state != null:
		#active_state.physics_update(delta)


func change_state(new_state: State) -> void:
	active_state = new_state

func on_state_change_request(new_state: State) -> void:
	change_state(new_state)
