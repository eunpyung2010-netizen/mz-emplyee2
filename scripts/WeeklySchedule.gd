extends Control

@onready var todo_list = $Panel/VBoxContainer/ScrollContainer/ContentContainer/TodoSection/TodoList
@onready var energy_check = $Panel/VBoxContainer/ScrollContainer/ContentContainer/EnergyCheck
@onready var lunch_options = $Panel/VBoxContainer/ScrollContainer/ContentContainer/ActivitiesSection/LunchOptions
@onready var evening_options = $Panel/VBoxContainer/ScrollContainer/ContentContainer/ActivitiesSection/EveningOptions
@onready var start_button = $Panel/VBoxContainer/ButtonContainer/StartWeekButton

var priority_sliders = {}
var selected_lunch = "exercise"
var selected_evening = "self_study"

func _ready():
	setup_todo_list()
	setup_activity_options()
	update_energy_check()

func setup_todo_list():
	# 기존 항목 제거
	for child in todo_list.get_children():
		child.queue_free()
	
	# 활성 ToDo 가져오기
	var active_todos = GameData.get_active_todos()
	
	if active_todos.is_empty():
		var label = Label.new()
		label.text = "이번 주 할 일이 없습니다!"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		todo_list.add_child(label)
		return
	
	# 각 ToDo에 대해 우선순위 설정 UI 생성
	for todo in active_todos:
		var todo_container = create_todo_priority_item(todo)
		todo_list.add_child(todo_container)

func create_todo_priority_item(todo: Dictionary) -> Control:
	var container = VBoxContainer.new()
	container.custom_minimum_size = Vector2(0, 100)
	
	# 헤더
	var header = HBoxContainer.new()
	
	var priority_icon = Label.new()
	var priority_text = {"urgent": "🔴", "important": "🟡", "normal": "⚪"}
	priority_icon.text = priority_text.get(todo["priority"], "⚪")
	header.add_child(priority_icon)
	
	var title_label = Label.new()
	title_label.text = "[%s] %s" % [todo.get("priority", "normal").to_upper(), todo["title"]]
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.theme_override_font_sizes/font_size = 16
	header.add_child(title_label)
	
	var deadline_label = Label.new()
	var days_left = todo["deadline_day"] - GameData.total_days_passed
	deadline_label.text = "D-%d" % days_left
	if days_left <= 2:
		deadline_label.modulate = Color(1, 0.3, 0.3)
	header.add_child(deadline_label)
	
	container.add_child(header)
	
	# 우선순위 슬라이더
	var priority_container = HBoxContainer.new()
	
	var priority_label = Label.new()
	priority_label.text = "에너지 배분:"
	priority_label.custom_minimum_size = Vector2(100, 0)
	priority_container.add_child(priority_label)
	
	var slider = HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 5
	slider.value = 33  # 기본값
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(_on_priority_changed.bind(todo["id"]))
	priority_container.add_child(slider)
	
	var value_label = Label.new()
	value_label.text = "33%"
	value_label.custom_minimum_size = Vector2(60, 0)
	priority_container.add_child(value_label)
	
	container.add_child(priority_container)
	
	# 슬라이더 저장
	priority_sliders[todo["id"]] = {
		"slider": slider,
		"label": value_label,
		"todo": todo
	}
	
	# 구분선
	var separator = HSeparator.new()
	container.add_child(separator)
	
	return container

func _on_priority_changed(value: float, todo_id: int):
	if todo_id in priority_sliders:
		priority_sliders[todo_id]["label"].text = "%d%%" % int(value)
	update_energy_check()

func update_energy_check():
	var total = 0
	for todo_id in priority_sliders:
		total += int(priority_sliders[todo_id]["slider"].value)
	
	energy_check.text = "에너지 배분 확인: %d%%" % total
	
	if total == 100:
		energy_check.modulate = Color(0.3, 1, 0.3)
		energy_check.text = "✅ " + energy_check.text
		start_button.disabled = false
	elif total < 100:
		energy_check.modulate = Color(1, 0.7, 0.3)
		energy_check.text = "⚠️ " + energy_check.text + " (부족)"
		start_button.disabled = true
	else:
		energy_check.modulate = Color(1, 0.3, 0.3)
		energy_check.text = "❌ " + energy_check.text + " (초과)"
		start_button.disabled = true

func setup_activity_options():
	# 점심시간 활동
	var lunch_activities = [
		{"id": "exercise", "name": "🏃 운동", "icon": "🏃"},
		{"id": "coffee", "name": "☕ 커피", "icon": "☕"},
		{"id": "rest", "name": "😴 휴식", "icon": "😴"}
	]
	
	var lunch_group = ButtonGroup.new()
	for activity in lunch_activities:
		var button = Button.new()
		button.text = activity["name"]
		button.toggle_mode = true
		button.button_group = lunch_group
		button.pressed.connect(_on_lunch_selected.bind(activity["id"]))
		if activity["id"] == selected_lunch:
			button.button_pressed = true
		lunch_options.add_child(button)
	
	# 퇴근 후 활동
	var evening_activities = [
		{"id": "self_study", "name": "📖 자기계발"},
		{"id": "hobby", "name": "🎮 취미"},
		{"id": "social", "name": "🍺 회식"},
		{"id": "overtime", "name": "💻 야근"}
	]
	
	var evening_group = ButtonGroup.new()
	for activity in evening_activities:
		var button = Button.new()
		button.text = activity["name"]
		button.toggle_mode = true
		button.button_group = evening_group
		button.pressed.connect(_on_evening_selected.bind(activity["id"]))
		if activity["id"] == selected_evening:
			button.button_pressed = true
		evening_options.add_child(button)

func _on_lunch_selected(activity_id: String):
	selected_lunch = activity_id

func _on_evening_selected(activity_id: String):
	selected_evening = activity_id

func _on_start_week_pressed():
	# 스케줄 데이터 수집
	var schedule_data = {
		"todos": [],
		"priority_allocation": {},
		"lunch_activity": selected_lunch,
		"evening_activity": selected_evening,
		"week_day": 1,
		"is_simulating": true
	}
	
	# 각 ToDo의 우선순위 저장
	for todo_id in priority_sliders:
		var priority = int(priority_sliders[todo_id]["slider"].value)
		schedule_data["priority_allocation"][todo_id] = priority
		schedule_data["todos"].append(priority_sliders[todo_id]["todo"])
	
	# GameData에 저장
	GameData.start_weekly_schedule(schedule_data)
	
	# 주간 시뮬레이션 화면으로 전환
	get_tree().change_scene_to_file("res://scenes/WeekSimulation.tscn")
