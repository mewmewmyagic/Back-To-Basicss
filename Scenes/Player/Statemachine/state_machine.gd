class_name StateMachine
extends Node

@export var initial_state: State
@export var character_body: PlatformerPlayer

var current_branch: Array[State] = [] #root -> leaf
var states: Dictionary = {} # StringName -> State

var _busy: bool = false

func _ready() -> void:
	_register(self)
	if initial_state:
		await _transition_to(initial_state.get_leaf())

func _register(node: Node) -> void:
	for child in node.get_children():
		if child is State:
			states[child.name] = child
			child.body = character_body
			child.parent_state = node if node is State else null
			child.transition_request.connect(_on_transition_requested)
			_register(child)

func _on_transition_requested(state_name: StringName) -> void:
	var new_state: State = states.get(state_name)
	if new_state == null:
		push_error("StateMachine: State '%s' not found." % state_name)
		return
	var leaf := new_state.get_leaf()
	if leaf == get_current_state():
		return
	await _transition_to(leaf)


func _transition_to(new_state: State) -> void:
	_busy = true
	var new_branch := new_state.get_branch_path()
	
	var common := 0
	while common < mini(current_branch.size(), new_branch.size()) \
			and current_branch[common] == new_branch[common]:
		common += 1
		
	while current_branch.size() > common:
		await current_branch.back().exit()
		current_branch.pop_back()
	
	for i in range(common, new_branch.size()):
		current_branch.append(new_branch[i])
		await current_branch[i].enter()
		
	_busy = false
		
func get_current_state() -> State:
	if current_branch.is_empty():
		return null
	return current_branch.back()

func _unhandled_input(event: InputEvent) -> void:
	if _busy:
		return
	for i in range(current_branch.size() - 1, -1, -1):
		current_branch[i].on_input(event)

# Update: parents first, then children.
func _process(delta: float) -> void:
	if _busy:
		return
	for s in current_branch:
		s.process(delta)

func _physics_process(delta: float) -> void:
	if _busy:
		return
	for s in current_branch:
		s.physics_process(delta)
