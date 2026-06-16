extends Node2D

#获取屏幕大小
var screen_size = DisplayServer.screen_get_size()

@onready var bird_node = $bird
@onready var food_node = $food
@onready var loudspeaker_node = $loudspeaker

func _ready() -> void:
	#将游戏窗口大小设为屏幕大小
	DisplayServer.window_set_size(screen_size)
	
	#设置节点位置
	bird_node.position = Vector2(screen_size.x*2/3,screen_size.y/2)
	food_node.position = Vector2(screen_size.x/3,screen_size.y/2)
	loudspeaker_node.position = Vector2(screen_size.x/2,screen_size.y*3/4)

func _input(event: InputEvent) -> void:
	#按下esc退出
	if event is InputEventKey and event.is_action_pressed("quit"):
		get_tree().quit()

#设置鼠标穿透		
func update_passthrough():
	var image = get_viewport().get_texture().get_image()
	var bitmap = BitMap.new()
	bitmap.create_from_image_alpha(image, 0.1)
	
	var polys = bitmap.opaque_to_polygons(get_viewport_rect(), 0.3)
	if polys.size() > 0:
		var combined = PackedVector2Array()
		for p in polys:
			combined.append_array(p)
		DisplayServer.window_set_mouse_passthrough(combined)	
		
#重设食物位置		
func reset_food():
	food_node.position = Vector2(screen_size.x/3,screen_size.y/2)
