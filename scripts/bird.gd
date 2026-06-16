extends CharacterBody2D

@onready var animation_node = $AnimatedSprite2D
@onready var food_node = $"../food"
@onready var loudspeaker_node = $"../loudspeaker"
@onready var timer_node = $Timer
var move_speed = 100
var angle = 0
var direction = Vector2.ZERO
var action_probability = 0.2
var center = Vector2(DisplayServer.screen_get_size())/2.0

# 状态
enum {
	IDLE,
	WALK,
	ACTION,
	TOUCH,
	CALLED,
	WAIT_TO_EAT,
	EAT
}

var state = IDLE

func _ready() -> void:
	animation_node.flip_h = false
	randomize()
	create_timer_idle()
	loudspeaker_node.is_called.connect(switch_to_called)
	animation_node.scale = Vector2(0.4,0.4)

func _process(delta: float) -> void:
	match state:
		IDLE:
			idle_state()
		WALK:
			walk_state()
		ACTION:
			action_state()
		TOUCH:
			touch_state()
		CALLED:
			called_state()
		WAIT_TO_EAT:
			wait_to_eat_state()
		EAT:
			eat_state()
			
	#判断food是否被拖拽	
	if food_node.is_dragging:
		state = WAIT_TO_EAT
		animation_node.scale = Vector2(0.5,0.5)
		timer_node.stop()
			
func idle_state():
	play_animation("idle")
	
func walk_state():
	play_animation("walk")
		
	move_and_slide()
	
func action_state():
	play_animation("action")
		
func touch_state():
	play_animation("touch")
		
func called_state():
	play_animation("called")
		
	#到达屏幕中心后切换状态为IDLE
	var distance_to_centre = position.distance_to(center)
	if distance_to_centre < 5:
		state = IDLE
		animation_node.scale = Vector2(0.4,0.4)	
	
	move_and_slide()
	
func wait_to_eat_state():
	play_animation("wait to eat")
	
	if food_node.position.x - position.x <= 0:
		animation_node.flip_h = false
	else:
		animation_node.flip_h = true
		
	#判断food是否被拖拽	
	if not food_node.is_dragging:
		state = IDLE
		animation_node.scale = Vector2(0.4,0.4)
		create_timer_idle()
		
func eat_state():
	play_animation("eat")
		
#播放动画		
func play_animation(animation_name):
	if not (animation_node.is_playing() and animation_node.animation == animation_name):
		animation_node.play(animation_name)
	
#从TOUCH,ACTION,EAT返回IDLE	
func _on_animated_sprite_2d_animation_finished() -> void:
	if animation_node.animation == "touch" or animation_node.animation == "action" or animation_node.animation == "eat":
		state = IDLE
		animation_node.scale = Vector2(0.4,0.4)
		create_timer_idle()

# 判断是否鼠标左键点击
func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index ==MOUSE_BUTTON_LEFT:
			if event.pressed:
				state = TOUCH
				animation_node.scale = Vector2(0.55,0.55)
				timer_node.stop()

#倒计时结束转换状态
func _on_timer_timeout() -> void:
	if state == IDLE:
		randomize_state()
	elif state == WALK:
		state = IDLE
		animation_node.scale = Vector2(0.4,0.4)

#随机行走或播放待机动作		
func randomize_state():
	if randf() < action_probability:
		state = ACTION
		animation_node.scale = Vector2(0.5,0.5)
	else:
		switch_to_walk()
		
#随机行走
func switch_to_walk():
	state = WALK
	animation_node.scale = Vector2(0.4,0.4)
	angle = randf() * TAU
	direction = Vector2(cos(angle),sin(angle))
	velocity = direction * move_speed
	create_timer_walk()
	#根据方向左右翻转
	if direction.x <= 0:
		animation_node.flip_h = false
	else:
		animation_node.flip_h = true
		
#向屏幕中心移动
func switch_to_called():
	#若bird在屏幕中心，则不触发动作
	var distance_to_centre = position.distance_to(center)
	if distance_to_centre < 5:
		return
	state = CALLED
	animation_node.scale = Vector2(0.5,0.5)
	direction = (center-position).normalized()
	velocity = direction * move_speed * 3
	if direction.x <= 0:
		animation_node.flip_h = false
	else:
		animation_node.flip_h = true

#创建倒计时		
func create_timer_idle():
	timer_node.wait_time = randf_range(0.5,2)
	timer_node.start()
	
func create_timer_walk():
	timer_node.wait_time = randf_range(2,4)
	timer_node.start()
	
#食物与角色重叠时将state转换为EAT
func eat_food():
	state = EAT
	animation_node.scale = Vector2(0.4,0.4)
