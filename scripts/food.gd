extends Area2D

@onready var birdnode = $"../bird"

# 是否处于拖拽状态
var is_dragging = false

# 与鼠标位置的偏移量
var drag_offset = Vector2.ZERO

# 拖拽移动
func _process(delta):
	if is_dragging:
		global_position = get_global_mouse_position() + drag_offset

# 判断是否鼠标左键点击
func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_dragging = true
				drag_offset = global_position - get_global_mouse_position()
			else:
				is_dragging = false
				check_eat()

#判断是否与bird节点重叠
func check_eat():
	for body in get_overlapping_bodies():
		if body == birdnode:
			body.call("eat_food")
			get_tree().current_scene.reset_food()
		
