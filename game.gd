extends Node2D

@onready var animation_player = $Area2D/AnimationPlayer
@onready var trigger_area = $CanvasLayer/ColorRect
@onready var close_button = $CanvasLayer/ColorRect/Control/CloseButton

var click_start_pos := Vector2i.ZERO
var window_start_pos := Vector2i.ZERO
var is_dragging := false

func _process(delta: float) -> void:
	# 窗口拖拽逻辑
	if is_dragging:
		var mouse_pos = DisplayServer.mouse_get_position()
		var delta_pos = mouse_pos - click_start_pos
		get_window().set_position(window_start_pos + delta_pos)
	
	# ===== 动画复位逻辑 =====
	var moving := false
	if Input.is_action_pressed("move_left"):
		moving = true
		play_anim_once("move_left")
	elif Input.is_action_pressed("move_right"):
		moving = true
		play_anim_once("move_right")
	# 如果没有按任何移动键，播放待机动画
	if not moving:
		play_anim_once("idle")

# 辅助函数：避免重复播放相同动画导致重头播
func play_anim_once(anim_name: String) -> void:
	if animation_player.current_animation != anim_name:
		animation_player.play(anim_name)

func _ready():
	trigger_area.mouse_entered.connect(_show_button)
	trigger_area.mouse_exited.connect(_hide_button)
	close_button.visible = false

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				click_start_pos = DisplayServer.mouse_get_position()
				window_start_pos = get_window().get_position()
				is_dragging = true
			else:
				is_dragging = false
				
func _show_button():
	close_button.visible = true

func _hide_button():
	close_button.visible = false

func _on_close_button_pressed():
	get_tree().quit()
