extends Area2D

signal is_called

#判断是否鼠标左键点击
func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index ==MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_called.emit()
