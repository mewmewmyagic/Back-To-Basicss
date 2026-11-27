extends Node
class_name State

signal transition_request(to: String)
@export var initial_substate: State
var parent_state: State

func enter() -> void:
	pass


func exit() -> void:
	pass


func on_input(_event: InputEvent) -> void:
	pass

func process(_delta: float) -> void:
	pass

func physics_process(_delta: float) -> void:
	pass


func get_leaf() -> State:
	if initial_substate:
		return initial_substate.get_leaf()
	for child in get_children():
		if child is State:
			return child.get_leaf()
	return self


func get_branch_path() -> Array[State]:
	var path: Array[State] = []
	var s: State = self
	while s:
		path.push_front(s)
		s = s.parent_state
	return path
