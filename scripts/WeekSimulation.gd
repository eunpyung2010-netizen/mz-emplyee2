extends Control

# UI 노드들
@onready var date_label = $VBoxContainer/TopBar/DateLabel
@onready var todo_progress = $VBoxContainer/MainContent/LeftPanel/VBoxContainer/TodoProgress
@onready var energy_label = $VBoxContainer/MainContent/LeftPanel/VBoxContainer/EnergyLabel
@onready var energy_bar = $VBoxContainer/MainContent/LeftPanel/VBoxContainer/EnergyBar
@onready var mood_label = $VBoxContainer/MainContent/LeftPanel/VBoxContainer/MoodLabel
@onready var character_sprite = $VBoxContainer/MainContent/CenterPanel/CharacterContainer/CharacterSprite
@onready var animation_label = $VBoxContainer/MainContent/CenterPanel/CharacterContainer/AnimationLabel
@onready var status_message = $VBoxContainer/MainContent/CenterPanel/CharacterContainer/StatusMessage
@onready var event_log = $VBoxContainer/MainContent/RightPanel/VBoxContainer/ScrollContainer/EventLog
@onready var simulation_timer = $SimulationTimer
@onready var event_panel = $EventPanel
@onready var event_title = $EventPanel/VBoxContainer/EventTitle
@onready var event_description = $EventPanel/VBoxContainer/EventDescription
@ononly var choices_container = $EventPanel/VBoxContainer/ChoicesContainer
@onready var pause_button = $VBoxContainer/TopBar/SpeedContainer/PauseButton

# 게임 상태
var current_day = 1  # 1-5
var current_time = "morning"  # morning, afternoon, evening
var time_progress = 0.0  # 0.0 - 1.0
var game_speed = 1.0
var is_paused = false
var events_triggered = 0

# 애니메이션 상태
var animation_states = ["working", "tired", "normal", "eating"]
var current_animation = "working"
var animation_frame = 0

func _ready():
	setup_week()
	load_character_sprite()
	add_log("📅 한 주가 시작되었습니다!")
	simulation_timer.start()

func setup_week():
	# 주간 스케줄 데이터 로드
	current_day = 1
	current_time = "morning"
	update_date_display()
	setup_todo_progress_bars()

func setup_todo_progress_bars():
	# 기존 자식 제거
	for child in todo_progress.get_children():
		child.queue_free()
	
	var schedule = GameData.weekly_schedule
	
	for todo in schedule["todos"]:
		var container = VBoxContainer.new()
		
		# 제목
		var title_label = Label.new()
		var priority_icon = {"urgent": "🔴", "important": "🟡", "normal": "⚪"}
		title_label.text = "%s %s" % [priority_icon.get(todo.get("priority", "normal"), "⚪"), todo["title"]]
		container.add_child(title_label)
		
		# 진행 바
		var progress_bar = ProgressBar.new()
		progress_bar.max_value = 100
		progress_bar.value = todo.get("progress", 0)
		progress_bar.show_percentage = true
		progress_bar.custom_minimum_size = Vector2(0, 20)
		container.add_child(progress_bar)
		
		todo_progress.add_child(container)

func update_date_display():
	var day_names = ["월", "화", "수", "목", "금"]
	var time_names = {
		"morning": "☀️ 오전",
		"afternoon": "🌤️ 오후",
		"evening": "🌙 저녁"
	}
	
	date_label.text = "📅 %s요일 %s" % [day_names[current_day - 1], time_names[current_time]]

func load_character_sprite():
	var mood = get_character_mood()
	var gender = GameData.employee_gender
	var texture_path = "res://sprites/characters/%s_%s.svg" % [gender, mood]
	
	if ResourceLoader.exists(texture_path):
		character_sprite.texture = load(texture_path)

func get_character_mood() -> String:
	var energy = GameData.stats.get("energy", 100)
	
	if energy < 30:
		return "exhausted"
	elif energy < 60:
		return "tired"
	elif current_time == "afternoon" and GameData.weekly_schedule.get("lunch_activity") == "exercise":
		return "happy"
	else:
		return "normal"

func _on_simulation_timer_timeout():
	if is_paused:
		return
	
	# 시간 진행
	time_progress += 0.1 * game_speed
	
	# 업무 진행
	process_work_progress()
	
	# 에너지 감소
	update_energy()
	
	# 상태 업데이트
	update_status()
	
	# 애니메이션 업데이트
	update_character_animation()
	
	# 시간 전환 체크
	if time_progress >= 1.0:
		advance_time()

func process_work_progress():
	var schedule = GameData.weekly_schedule
	var todos = schedule["todos"]
	var allocations = schedule["priority_allocation"]
	
	for todo in todos:
		if todo.get("completed", false):
			continue
		
		var todo_id = todo["id"]
		var allocation = allocations.get(todo_id, 0)
		
		if allocation > 0:
			# 우선순위에 따라 진행
			var progress_amount = (allocation / 100.0) * 2.0 * game_speed  # 1타임당 2% 기본
			
			# 에너지 효율 적용
			var energy = GameData.stats.get("energy", 100)
			if energy < 30:
				progress_amount *= 0.6
			elif energy < 60:
				progress_amount *= 0.8
			
			todo["progress"] = min(100, todo["progress"] + progress_amount)
			
			# 완료 체크
			if todo["progress"] >= 100:
				todo["completed"] = true
				add_log("[color=green]✅ '%s' 완료![/color]" % todo["title"])
	
	# UI 업데이트
	update_todo_progress_bars()

func update_todo_progress_bars():
	var todos = GameData.weekly_schedule["todos"]
	var containers = todo_progress.get_children()
	
	for i in range(min(todos.size(), containers.size())):
		var progress_bar = containers[i].get_child(1) as ProgressBar
		if progress_bar:
			progress_bar.value = todos[i].get("progress", 0)

func update_energy():
	# 에너지 점진적 감소
	var energy_cost = 0.5 * game_speed
	GameData.change_stat("energy", -energy_cost)
	
	var energy = GameData.stats.get("energy", 100)
	energy_bar.value = energy
	energy_label.text = "⚡ 에너지: %d%%" % int(energy)
	
	# 색상 변경
	if energy < 30:
		energy_bar.modulate = Color(1, 0.3, 0.3)
	elif energy < 60:
		energy_bar.modulate = Color(1, 0.7, 0.3)
	else:
		energy_bar.modulate = Color(0.3, 1, 0.3)

func update_status():
	var energy = GameData.stats.get("energy", 100)
	var mood_text = ""
	
	if energy < 30:
		mood_text = "😫 매우 피곤함"
	elif energy < 60:
		mood_text = "😓 피곤함"
	else:
		mood_text = "😊 좋음"
	
	mood_label.text = "컨디션: %s" % mood_text
	
	# 현재 작업 중인 할일 표시
	var todos = GameData.weekly_schedule["todos"]
	var current_todo = null
	
	for todo in todos:
		if not todo.get("completed", false) and todo.get("progress", 0) < 100:
			current_todo = todo
			break
	
	if current_todo:
		status_message.text = "'%s' 진행 중..." % current_todo["title"]
	else:
		status_message.text = "모든 업무 완료!"

func update_character_animation():
	# 간단한 텍스트 애니메이션
	var energy = GameData.stats.get("energy", 100)
	
	if current_time == "afternoon" and time_progress > 0.4 and time_progress < 0.6:
		animation_label.text = "🍱 점심시간..."
		load_character_sprite()  # 상태 변경
	elif energy < 30:
		animation_label.text = "😫 너무 피곤해..."
	elif energy < 60:
		animation_label.text = "💼 일하는 중... 😓"
	else:
		var work_animations = [
			"💼 타닥타닥...",
			"📊 보고서 작성 중...",
			"📧 메일 확인 중...",
			"🤔 고민 중..."
		]
		animation_label.text = work_animations[int(time_progress * 10) % work_animations.size()]

func advance_time():
	time_progress = 0.0
	
	match current_time:
		"morning":
			current_time = "afternoon"
			add_log("🌤️ 오후가 되었습니다")
			
			# 점심 활동 처리
			process_lunch_activity()
			
		"afternoon":
			current_time = "evening"
			add_log("🌙 저녁이 되었습니다")
			
			# 퇴근 후 활동 선택
			process_evening_activity()
			
		"evening":
			advance_day()
	
	update_date_display()
	
	# 이벤트 발생 체크 (월 2회 = 주 0.4회)
	if randf() < 0.15 and events_triggered < 2:
		call_deferred("trigger_weekly_event")

func advance_day():
	current_day += 1
	current_time = "morning"
	
	# 에너지 회복
	GameData.change_stat("energy", 100)
	
	var day_names = ["월", "화", "수", "목", "금"]
	if current_day <= 5:
		add_log("\n[color=cyan]📅 %s요일이 시작되었습니다![/color]" % day_names[current_day - 1])
	
	# 주 완료 체크
	if current_day > 5:
		finish_week()

func process_lunch_activity():
	var activity = GameData.weekly_schedule.get("lunch_activity", "rest")
	
	match activity:
		"exercise":
			GameData.change_stat("energy", -10)
			GameData.change_stat("stress", -10)
			GameData.change_stat("mental_health", 10)
			add_log("🏃 운동으로 기분 전환!")
		"coffee":
			GameData.change_stat("social", 5)
			GameData.change_stat("mental_health", 5)
			add_log("☕ 동료들과 커피 타임")
		"rest":
			GameData.change_stat("energy", 5)
			add_log("😴 짧은 휴식")

func process_evening_activity():
	var activity = GameData.weekly_schedule.get("evening_activity", "rest")
	
	match activity:
		"self_study":
			GameData.change_stat("expertise", 3)
			GameData.change_stat("energy", -15)
			add_log("📖 자기계발 시간")
		"hobby":
			GameData.change_stat("mental_health", 10)
			GameData.change_stat("stress", -15)
			add_log("🎮 취미 활동으로 힐링")
		"social":
			GameData.change_stat("social", 5)
			GameData.change_stat("stress", -10)
			add_log("🍺 동료들과 회식")
		"overtime":
			# 야근 처리 (업무 진행 부스트)
			var todos = GameData.weekly_schedule["todos"]
			for todo in todos:
				if not todo.get("completed", false):
					todo["progress"] = min(100, todo["progress"] + 20)
			GameData.change_stat("stress", 20)
			GameData.change_stat("energy", -30)
			add_log("💻 야근으로 업무 몰아치기")

func finish_week():
	simulation_timer.stop()
	
	# 최종 결과 계산
	var completed_count = 0
	var total_count = GameData.weekly_schedule["todos"].size()
	
	for todo in GameData.weekly_schedule["todos"]:
		if todo.get("completed", false) or todo.get("progress", 0) >= 100:
			completed_count += 1
			GameData.complete_todo(todo["id"])
	
	add_log("\n[color=yellow]🎉 한 주가 끝났습니다![/color]")
	add_log("완료: %d / %d" % [completed_count, total_count])
	
	# 주간 결과 화면으로
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file("res://scenes/WeekResult.tscn")

func trigger_weekly_event():
	is_paused = true
	events_triggered += 1
	
	var events = [
		{
			"title": "🚨 긴급 업무 추가",
			"description": "수요일 오후, 박부장이 다가옵니다.\n\n\"김대리, 미안한데 내일까지 이 자료 좀 정리해줄 수 있어?\"\n\n새 업무가 추가됩니다!",
			"choices": [
				{"text": "✅ 수락하고 우선순위 조정", "effect": "accept"},
				{"text": "💻 야근해서 모두 처리", "effect": "overtime"},
				{"text": "❌ 정중히 거절", "effect": "decline"}
			]
		},
		{
			"title": "😫 몸이 안 좋아요",
			"description": "목요일 오후, 두통이 심해집니다.\n\n에너지: %d%%\n스트레스: %d\n\n어떻게 하시겠습니까?" % [GameData.stats.get("energy", 100), GameData.stats.get("stress", 0)],
			"choices": [
				{"text": "🏥 조퇴하고 쉬기", "effect": "rest_early"},
				{"text": "💊 약 먹고 버티기", "effect": "push_through"},
				{"text": "🎫 휴식권 사용", "effect": "use_ticket"}
			]
		}
	]
	
	var event = events[randi() % events.size()]
	
	event_panel.show()
	event_title.text = event["title"]
	event_description.text = event["description"]
	
	# 선택지 버튼
	for child in choices_container.get_children():
		child.queue_free()
	
	for choice in event["choices"]:
		var button = Button.new()
		button.text = choice["text"]
		button.custom_minimum_size = Vector2(0, 50)
		button.pressed.connect(_on_event_choice.bind(choice["effect"]))
		choices_container.add_child(button)

func _on_event_choice(effect: String):
	match effect:
		"accept":
			add_log("[color=yellow]긴급 업무를 수락했습니다[/color]")
			GameData.change_trust(5)
		"overtime":
			add_log("[color=red]야근으로 모두 처리합니다![/color]")
			GameData.change_stat("stress", 25)
			GameData.change_trust(10)
		"decline":
			add_log("[color=gray]거절했습니다[/color]")
			GameData.change_trust(-5)
		"rest_early":
			add_log("[color=green]조퇴하여 휴식합니다[/color]")
			GameData.change_stat("mental_health", 20)
			GameData.change_stat("stress", -20)
		"push_through":
			add_log("[color=orange]약을 먹고 버팁니다[/color]")
			GameData.change_stat("mental_health", -10)
		"use_ticket":
			if GameData.items.get("rest_ticket", 0) > 0:
				GameData.use_item("rest_ticket")
				add_log("[color=cyan]휴식권을 사용했습니다![/color]")
			else:
				add_log("[color=red]휴식권이 없습니다[/color]")
	
	event_panel.hide()
	is_paused = false

func add_log(message: String):
	event_log.text += "\n" + message

func _on_fast_forward_pressed():
	game_speed = 2.0 if game_speed == 1.0 else 1.0

func _on_pause_pressed():
	is_paused = !is_paused
	pause_button.text = "▶️ 재개" if is_paused else "⏸️ 일시정지"
