extends Control

@onready var name_input = $Panel/VBoxContainer/NameInput
@onready var male_button = $Panel/VBoxContainer/GenderContainer/MaleButton
@onready var female_button = $Panel/VBoxContainer/GenderContainer/FemaleButton
@onready var department_option = $Panel/VBoxContainer/DepartmentOption
@onready var preview_image = $Panel/VBoxContainer/PreviewContainer/PreviewImage

var selected_gender = "male"

func _ready():
	# 부서 옵션 추가
	department_option.add_item("기획팀")
	department_option.add_item("개발팀")
	department_option.add_item("마케팅팀")
	department_option.add_item("인사팀")
	department_option.add_item("재무팀")
	
	# 기본 남자 선택
	male_button.button_pressed = true
	update_preview()

func _on_male_button_toggled(button_pressed):
	if button_pressed:
		selected_gender = "male"
		female_button.button_pressed = false
		update_preview()

func _on_female_button_toggled(button_pressed):
	if button_pressed:
		selected_gender = "female"
		male_button.button_pressed = false
		update_preview()

func update_preview():
	# 프리뷰 이미지 업데이트
	var texture_path = "res://sprites/characters/%s_normal.png" % selected_gender
	if ResourceLoader.exists(texture_path):
		preview_image.texture = load(texture_path)

func _on_start_game_button_pressed():
	# 이름 설정
	if name_input.text.strip_edges() != "":
		GameData.employee_name = name_input.text.strip_edges()
	else:
		if selected_gender == "male":
			GameData.employee_name = "김신입"
		else:
			GameData.employee_name = "이신입"
	
	# 성별 설정
	GameData.employee_gender = selected_gender
	
	# 부서 설정
	GameData.department = department_option.get_item_text(department_option.selected)
	
	# 부서별 초기 스탯 조정
	match GameData.department:
		"개발팀":
			GameData.change_stat("expertise", 10)
			GameData.change_stat("creativity", 5)
		"마케팅팀":
			GameData.change_stat("creativity", 10)
			GameData.change_stat("social", 5)
		"인사팀":
			GameData.change_stat("social", 10)
			GameData.change_stat("work_skill", 5)
		"재무팀":
			GameData.change_stat("work_skill", 10)
			GameData.change_stat("expertise", 5)
		_: # 기획팀
			GameData.change_stat("creativity", 5)
			GameData.change_stat("work_skill", 5)
	
	# 첫 주간 ToDo 생성
	GameData.generate_weekly_todos()
	
	# 게임 메인 화면으로 전환
	get_tree().change_scene_to_file("res://scenes/GameMain.tscn")

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
