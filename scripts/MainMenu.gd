extends Control

func _ready():
	pass

func _on_start_button_pressed():
	get_tree().change_scene_to_file("res://scenes/CharacterCreation.tscn")

func _on_continue_button_pressed():
	# TODO: 세이브 로드 기능
	pass

func _on_settings_button_pressed():
	# TODO: 설정 화면
	pass

func _on_quit_button_pressed():
	get_tree().quit()
