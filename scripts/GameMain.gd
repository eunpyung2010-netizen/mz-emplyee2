extends Control

# UI 요소들
@onready var character_avatar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/AvatarContainer/CharacterAvatar
@onready var name_label = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/InfoContainer/NameLabel
@onready var date_label = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/InfoContainer/DateLabel
@onready var time_label = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/InfoContainer/TimeLabel
@onready var money_label = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/InfoContainer/MoneyLabel
@onready var energy_label = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/InfoContainer/EnergyLabel

# 능력치 바들
@onready var work_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/StatsContainer/WorkBar
@onready var social_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/StatsContainer/SocialBar
@onready var mental_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/StatsContainer/MentalBar
@onready var expertise_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/StatsContainer/ExpertiseBar
@onready var creativity_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/StatsContainer/CreativityBar
@onready var stress_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/StatsContainer/StressBar
@onready var reputation_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/StatsContainer/ReputationBar
@onready var energy_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/StatsContainer/EnergyBar

# 관계도
@onready var boss_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/RelationshipContainer/BossBar
@onready var senior_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/RelationshipContainer/SeniorBar
@onready var colleague_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/RelationshipContainer/ColleagueBar
@onready var mentor_bar = $HBoxContainer/LeftPanel/ScrollContainer/VBoxContainer/RelationshipContainer/MentorBar

# ToDo 리스트
@onready var todo_container = $HBoxContainer/CenterPanel/VBoxContainer/TopContainer/TodoPanel/VBoxContainer/TodoScroll/TodoList

# 활동 선택 및 결과
@onready var activity_description = $HBoxContainer/CenterPanel/VBoxContainer/ActivityDescription
@onready var activity_result = $HBoxContainer/CenterPanel/VBoxContainer/TopContainer/ResultPanel/VBoxContainer/ResultScroll/ActivityResult
@onready var activity_grid = $HBoxContainer/CenterPanel/VBoxContainer/ActivityGrid

# 이벤트 패널
@onready var event_panel = $EventPanel
@onready var event_title = $EventPanel/EventContainer/EventTitle
@onready var event_description = $EventPanel/EventContainer/EventDescription
@onready var event_choices = $EventPanel/EventContainer/ChoicesContainer
@onready var event_feedback = $EventPanel/EventContainer/FeedbackLabel

# 활동 목록
var activities = []
var current_event = null
var selected_todo_id = -1  # 선택된 할 일 ID (-1은 선택 안됨)
var tutorial_step = 0  # 튜토리얼 단계
var showing_unlock_message = false  # 해금 메시지 표시 중

func _ready():
	# 노드 존재 확인
	if not character_avatar:
		push_error("character_avatar not found!")
		return
	if not activity_grid:
		push_error("activity_grid not found!")
		return
	
	# 이벤트 연결
	EventManager.event_triggered.connect(_on_event_triggered)
	EventManager.event_completed.connect(_on_event_completed)
	
	# 활동 목록 초기화
	setup_activities()
	create_activity_buttons()
	
	# 초기 결과 메시지
	activity_result.text = "활동을 선택하면\n결과가 여기에 표시됩니다."
	
	# UI 업데이트
	update_all_ui()
	
	# 이벤트 패널 숨기기
	event_panel.hide()
	
	# 경연대회 체크
	if GameData.check_competition_available():
		call_deferred("show_competition_notification")
	
	# 튜토리얼 시작
	elif not GameData.game_settings["tutorial_completed"] and GameData.game_settings["show_tips"]:
		call_deferred("start_tutorial")
	else:
		# 랜덤 이벤트 체크 (30% 확률)
		if randf() < 0.3:
			call_deferred("trigger_random_event")

func create_activity_buttons():
	# 기존 버튼 제거
	for child in activity_grid.get_children():
		child.queue_free()
	
	# 활동 버튼 생성 (GridContainer에 3열로)
	for i in range(activities.size()):
		var activity = activities[i]
		var button = Button.new()
		button.text = activity["name"]
		button.custom_minimum_size = Vector2(200, 45)
		button.pressed.connect(_on_activity_button_pressed.bind(i))
		
		# 마우스 오버 시 설명 표시
		button.mouse_entered.connect(_on_activity_button_hovered.bind(i))
		
		activity_grid.add_child(button)

func _on_activity_button_hovered(activity_index: int):
	var activity = activities[activity_index]
	var desc = "[b]%s[/b]\n\n%s\n\n" % [activity["name"], activity["description"]]
	
	if "money_cost" in activity and activity["money_cost"] > 0:
		desc += "💰 비용: %s원\n" % format_number(activity["money_cost"])
	
	desc += "⏰ 소요 시간: %d 타임슬롯\n" % activity["time_cost"]
	desc += "⚡ 에너지: %d\n" % activity["energy_cost"]
	
	if activity_description:
		activity_description.text = desc

func setup_activities():
	# 전체 활동 목록
	var all_activities = [
		{
			"name": "📊 업무 처리",
			"type": "work",
			"time_cost": 1,
			"energy_cost": 15,
			"effects": {
				"work_skill": 8,
				"expertise": 5,
				"mental_health": -10,
				"stress": 10
			},
			"description": "오늘의 업무를 처리합니다. ToDo 항목 진행도가 올라갑니다.",
			"todo_progress": 40,
			"available_times": ["morning", "afternoon"]
		},
		{
			"name": "💻 집중 업무 (야근)",
			"type": "overtime",
			"time_cost": 2,
			"energy_cost": 30,
			"effects": {
				"work_skill": 15,
				"expertise": 10,
				"mental_health": -25,
				"stress": 20,
				"reputation": 5
			},
			"description": "야근하며 업무에 집중합니다. 많은 진전이 있지만 매우 피곤합니다.",
			"todo_progress": 60,
			"relationship_change": {"boss": 5},
			"available_times": ["evening"]
		},
		{
			"name": "📚 직무 교육",
			"type": "training",
			"time_cost": 1,
			"energy_cost": 10,
			"money_cost": 50000,
			"effects": {
				"expertise": 15,
				"work_skill": 5,
				"mental_health": -5
			},
			"description": "전문 지식을 쌓습니다.",
			"available_times": ["morning", "afternoon", "evening"]
		},
		{
			"name": "☕ 동료와 커피",
			"type": "social",
			"time_cost": 1,
			"energy_cost": 5,
			"money_cost": 15000,
			"effects": {
				"social": 10,
				"mental_health": 10,
				"stress": -5
			},
			"description": "동료들과 수다를 떨며 친목을 다집니다.",
			"relationship_change": {"colleague": 10, "senior": 5},
			"available_times": ["morning", "afternoon"]
		},
		{
			"name": "🎯 멘토링",
			"type": "mentoring",
			"time_cost": 1,
			"energy_cost": 10,
			"effects": {
				"work_skill": 8,
				"expertise": 8,
				"social": 5,
				"mental_health": 5
			},
			"description": "멘토의 조언으로 많은 것을 배웁니다.",
			"relationship_change": {"mentor": 15},
			"available_times": ["afternoon", "evening"]
		},
		{
			"name": "🏃 점심시간 운동",
			"type": "exercise",
			"time_cost": 1,
			"energy_cost": -10,
			"effects": {
				"mental_health": 15,
				"stress": -15,
				"creativity": 5
			},
			"description": "가벼운 운동으로 기분 전환합니다.",
			"available_times": ["afternoon"]
		},
		{
			"name": "🏖️ 휴가 사용",
			"type": "vacation",
			"time_cost": 3,
			"energy_cost": -30,
			"effects": {
				"mental_health": 40,
				"stress": -40,
				"creativity": 10
			},
			"description": "하루 쉬면서 완전히 재충전합니다.",
			"todo_penalty": true,
			"available_times": ["morning"]
		},
		{
			"name": "💡 아이디어 회의",
			"type": "meeting",
			"time_cost": 1,
			"energy_cost": 10,
			"effects": {
				"creativity": 12,
				"social": 8,
				"work_skill": 5,
				"stress": 5
			},
			"description": "창의적인 아이디어를 내고 토론합니다.",
			"relationship_change": {"boss": 3},
			"available_times": ["morning", "afternoon"]
		},
		{
			"name": "📖 자기계발",
			"type": "study",
			"time_cost": 1,
			"energy_cost": 10,
			"money_cost": 20000,
			"effects": {
				"expertise": 10,
				"creativity": 8,
				"mental_health": 5
			},
			"description": "독서나 강의로 스스로를 발전시킵니다.",
			"available_times": ["evening"]
		},
		{
			"name": "🍺 회식 참여",
			"type": "dinner",
			"time_cost": 1,
			"energy_cost": 10,
			"money_cost": 30000,
			"effects": {
				"social": 15,
				"mental_health": 5,
				"stress": -10,
				"reputation": 5
			},
			"description": "동료들과 회식을 즐깁니다.",
			"relationship_change": {"boss": 5, "colleague": 10, "senior": 5},
			"available_times": ["evening"]
		},
		{
			"name": "🎮 취미생활",
			"type": "hobby",
			"time_cost": 1,
			"energy_cost": -5,
			"money_cost": 10000,
			"effects": {
				"mental_health": 20,
				"stress": -20,
				"creativity": 10
			},
			"description": "개인 시간을 즐기며 재충전합니다.",
			"available_times": ["evening"]
		},
		# === 해금 활동들 ===
		{
			"name": "🎓 고급 교육",
			"type": "advanced_training",
			"time_cost": 2,
			"energy_cost": 20,
			"money_cost": 100000,
			"effects": {
				"expertise": 25,
				"work_skill": 10,
				"creativity": 10
			},
			"description": "전문성 60+ 필요. 고급 전문 지식을 습득합니다.",
			"available_times": ["morning", "afternoon", "evening"],
			"unlock_required": "advanced_training"
		},
		{
			"name": "👔 리더십 워크샵",
			"type": "leadership",
			"time_cost": 2,
			"energy_cost": 15,
			"money_cost": 80000,
			"effects": {
				"work_skill": 15,
				"social": 20,
				"reputation": 10
			},
			"description": "업무능력 70+, 대인관계 60+ 필요. 리더십을 기릅니다.",
			"available_times": ["afternoon", "evening"],
			"relationship_change": {"boss": 10, "senior": 5},
			"unlock_required": "leadership_workshop"
		},
		{
			"name": "💼 외부 컨설팅",
			"type": "consulting",
			"time_cost": 2,
			"energy_cost": 25,
			"money_gain": 500000,
			"effects": {
				"expertise": 15,
				"reputation": 15,
				"creativity": 10,
				"stress": 15
			},
			"description": "전문성 80+ 필요. 외부 기관에 자문을 제공합니다.",
			"available_times": ["evening"],
			"unlock_required": "consulting"
		},
		{
			"name": "🎉 팀 빌딩 행사",
			"type": "team_building",
			"time_cost": 2,
			"energy_cost": 10,
			"money_cost": 50000,
			"effects": {
				"social": 30,
				"mental_health": 15,
				"stress": -25,
				"creativity": 10
			},
			"description": "대인관계 80+ 필요. 팀 전체와 유대감을 쌓습니다.",
			"available_times": ["evening"],
			"relationship_change": {"boss": 10, "colleague": 15, "senior": 10},
			"unlock_required": "team_building"
		}
	]
	
	# 현재 시간대에 맞는 활동만 필터링
	activities = []
	for activity in all_activities:
		# 시간대 체크
		if GameData.current_time_slot not in activity["available_times"]:
			continue
		
		# 해금 조건 체크
		if "unlock_required" in activity:
			if not GameData.is_activity_unlocked(activity["unlock_required"]):
				continue
		
		activities.append(activity)

func update_all_ui():
	update_basic_info()
	update_stats()
	update_relationships()
	update_character_avatar()
	update_todo_list()
	update_activity_title()

func update_activity_title():
	# 활동 선택 영역의 제목을 현재 시간으로 업데이트
	var title_node = get_node_or_null("HBoxContainer/CenterPanel/VBoxContainer/ActivityTitle")
	if title_node:
		var day_names = ["월", "화", "수", "목", "금"]
		var time_names = {"morning": "☀️ 오전 타임", "afternoon": "🌤️ 오후 타임", "evening": "🌙 퇴근 후"}
		title_node.text = "🎯 %s요일 %s - 활동 선택" % [
			day_names[GameData.current_day - 1],
			time_names[GameData.current_time_slot]
		]

func update_basic_info():
	name_label.text = "%s (%s)" % [GameData.employee_name, GameData.job_title]
	
	var day_names = ["월", "화", "수", "목", "금"]
	var day_emoji = ["📅", "📅", "📅", "📅", "🎉"]  # 금요일은 특별히
	date_label.text = "%s %d년 %d월 %d주차 - %s요일" % [
		day_emoji[GameData.current_day - 1],
		GameData.current_year,
		GameData.current_month,
		GameData.current_week,
		day_names[GameData.current_day - 1]
	]
	
	var time_names = {"morning": "☀️ 오전 (1/3)", "afternoon": "🌤️ 오후 (2/3)", "evening": "🌙 퇴근 후 (3/3)"}
	time_label.text = time_names[GameData.current_time_slot]
	
	money_label.text = "💰 %s원" % format_number(GameData.money)
	
	# 에너지 표시
	if energy_label:
		var energy = GameData.stats.get("energy", 100)
		var energy_icon = "⚡"
		if energy < 30:
			energy_icon = "🔋"
		elif energy < 60:
			energy_icon = "🔌"
		energy_label.text = "%s 에너지: %d%%" % [energy_icon, energy]

func update_stats():
	work_bar.value = GameData.stats["work_skill"]
	social_bar.value = GameData.stats["social"]
	mental_bar.value = GameData.stats["mental_health"]
	expertise_bar.value = GameData.stats["expertise"]
	creativity_bar.value = GameData.stats["creativity"]
	stress_bar.value = GameData.stats["stress"]
	reputation_bar.value = GameData.stats["reputation"]
	
	# 에너지 바
	if energy_bar:
		var energy = GameData.stats.get("energy", 100)
		energy_bar.value = energy
		
		# 에너지에 따른 색상
		if energy < 30:
			energy_bar.modulate = Color(1, 0.3, 0.3)
		elif energy < 60:
			energy_bar.modulate = Color(1, 0.7, 0.3)
		else:
			energy_bar.modulate = Color(0.3, 1, 0.3)
	
	# 정신 건강에 따른 색상 변경
	if GameData.stats["mental_health"] < 30:
		mental_bar.modulate = Color(1, 0.3, 0.3)
	elif GameData.stats["mental_health"] < 50:
		mental_bar.modulate = Color(1, 0.7, 0.3)
	else:
		mental_bar.modulate = Color(0.3, 1, 0.3)
	
	# 스트레스에 따른 색상
	if GameData.stats["stress"] > 70:
		stress_bar.modulate = Color(1, 0.3, 0.3)
	elif GameData.stats["stress"] > 50:
		stress_bar.modulate = Color(1, 0.7, 0.3)
	else:
		stress_bar.modulate = Color(0.3, 1, 0.3)

func update_relationships():
	boss_bar.value = GameData.get_relationship_level("boss")
	senior_bar.value = GameData.get_relationship_level("senior")
	colleague_bar.value = GameData.get_relationship_level("colleague")
	mentor_bar.value = GameData.get_relationship_level("mentor")

func update_character_avatar():
	var mood = GameData.get_character_mood()
	var gender = GameData.employee_gender
	var texture_path = "res://sprites/characters/%s_%s.png" % [gender, mood]
	
	if ResourceLoader.exists(texture_path):
		character_avatar.texture = load(texture_path)

func update_todo_list():
	# 기존 항목 제거
	for child in todo_container.get_children():
		child.queue_free()
	
	# 활성 ToDo 가져오기
	var active_todos = GameData.get_active_todos()
	
	if active_todos.is_empty():
		var label = Label.new()
		label.text = "현재 할 일이 없습니다!"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		todo_container.add_child(label)
		return
	
	# ToDo 항목 표시
	for todo in active_todos:
		var todo_item = create_todo_item(todo)
		todo_container.add_child(todo_item)

func create_todo_item(todo: Dictionary) -> Control:
	var container = VBoxContainer.new()
	
	# 우선순위 색상
	var priority_colors = {
		"urgent": Color(1, 0.3, 0.3),
		"important": Color(1, 0.7, 0.3),
		"normal": Color(0.7, 0.7, 0.7)
	}
	
	# 클릭 가능한 버튼으로 만들기
	var button = Button.new()
	button.custom_minimum_size = Vector2(0, 60)
	
	# 선택 상태 표시
	if selected_todo_id == todo["id"]:
		button.modulate = Color(0.7, 1, 0.7)  # 선택된 항목은 초록색
	
	var header = HBoxContainer.new()
	
	# 우선순위 표시
	var priority_label = Label.new()
	var priority_text = {"urgent": "🔴", "important": "🟡", "normal": "⚪"}
	priority_label.text = priority_text.get(todo["priority"], "⚪")
	header.add_child(priority_label)
	
	# 제목
	var title_label = Label.new()
	title_label.text = todo["title"]
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_label)
	
	# 마감일
	var days_left = todo["deadline_day"] - GameData.total_days_passed
	var deadline_label = Label.new()
	if days_left < 0:
		deadline_label.text = "⚠️ 기한 초과!"
		deadline_label.modulate = Color(1, 0.3, 0.3)
	elif days_left == 0:
		deadline_label.text = "⏰ 오늘까지"
		deadline_label.modulate = Color(1, 0.7, 0.3)
	else:
		deadline_label.text = "D-%d" % days_left
	header.add_child(deadline_label)
	
	container.add_child(header)
	
	# 진행률 바
	var progress_bar = ProgressBar.new()
	progress_bar.max_value = 100
	progress_bar.value = todo["progress"]
	progress_bar.show_percentage = true
	progress_bar.custom_minimum_size = Vector2(0, 20)
	container.add_child(progress_bar)
	
	# 버튼에 컨테이너 추가
	button.add_child(container)
	button.pressed.connect(_on_todo_selected.bind(todo["id"]))
	
	# 구분선을 포함하는 최종 컨테이너
	var final_container = VBoxContainer.new()
	final_container.add_child(button)
	
	var separator = HSeparator.new()
	final_container.add_child(separator)
	
	return final_container

func _on_todo_selected(todo_id: int):
	# ToDo 선택/해제 토글
	if selected_todo_id == todo_id:
		selected_todo_id = -1  # 이미 선택된 항목 다시 클릭 시 선택 해제
	else:
		selected_todo_id = todo_id
	
	# UI 업데이트
	update_todo_list()
	
	# 피드백 메시지
	if selected_todo_id >= 0:
		var todos = GameData.get_active_todos()
		var selected_todo = null
		for todo in todos:
			if todo["id"] == selected_todo_id:
				selected_todo = todo
				break
		
		if selected_todo:
			activity_result.text = "[color=cyan]✅ 선택됨: %s[/color]\n\n업무 처리 활동 시 이 항목이 진행됩니다." % selected_todo["title"]
	else:
		activity_result.text = "할 일 선택이 해제되었습니다.\n업무 처리 시 가장 위의 항목이 자동으로 처리됩니다."

func _on_activity_button_pressed(activity_index: int):
	var activity = activities[activity_index]
	
	# 에너지 체크
	var energy = GameData.stats.get("energy", 100)
	if energy < 10:
		if activity_result:
			activity_result.text = "[color=red][b]⚡ 에너지가 너무 부족합니다![/b][/color]\n\n에너지: %d%%\n\n휴식을 취하거나 다음 날을 기다리세요." % energy
		return
	
	# 돈 체크
	if "money_cost" in activity and activity["money_cost"] > 0:
		if GameData.money < activity["money_cost"]:
			if activity_result:
				activity_result.text = "[color=red][b]💸 돈이 부족합니다![/b][/color]\n\n필요: %s원\n현재: %s원" % [
					format_number(activity["money_cost"]),
					format_number(GameData.money)
				]
			return
	
	# 활동 실행
	execute_activity(activity)
	
	# 시간 진행
	GameData.advance_time()
	
	# 해금 체크
	check_and_show_unlocks()
	
	# 활동 목록 재구성 (시간대 변경 및 해금 반영)
	setup_activities()
	create_activity_buttons()
	
	# UI 업데이트
	update_all_ui()
	
	# 게임 종료 체크
	if GameData.check_game_end():
		get_tree().change_scene_to_file("res://scenes/Ending.tscn")
		return
	
	# 랜덤 이벤트 (20% 확률)
	if randf() < 0.2:
		trigger_random_event()

func execute_activity(activity: Dictionary):
	var feedback = "[b]✅ %s[/b]\n\n" % activity["name"]
	
	# 에너지 소비
	var energy_cost = activity.get("energy_cost", 0)
	GameData.change_stat("energy", -energy_cost)
	if energy_cost > 0:
		feedback += "⚡ -%d 에너지\n" % energy_cost
	elif energy_cost < 0:
		feedback += "⚡ +%d 에너지 회복\n" % abs(energy_cost)
	
	# 에너지 부족 시 효율 감소
	var efficiency = 1.0
	if GameData.stats["energy"] < 30:
		efficiency = 0.6
		feedback += "[color=yellow]⚠️ 에너지 부족! 효율 40% 감소[/color]\n"
	elif GameData.stats["energy"] < 60:
		efficiency = 0.8
		feedback += "[color=yellow]⚠️ 피로함. 효율 20% 감소[/color]\n"
	
	# 돈 소비
	if "money_cost" in activity:
		GameData.spend_money(activity["money_cost"])
		feedback += "💰 -%s원\n" % format_number(activity["money_cost"])
	
	# 돈 획득 (컨설팅 등)
	if "money_gain" in activity:
		GameData.earn_money(activity["money_gain"])
		feedback += "💰 +%s원 수입!\n" % format_number(activity["money_gain"])
	
	# 능력치 변화 (효율 적용)
	if "effects" in activity:
		for stat in activity["effects"]:
			var change = int(activity["effects"][stat] * efficiency)
			GameData.change_stat(stat, change)
			
			var stat_name = get_stat_name(stat)
			var sign = "+" if change > 0 else ""
			var color = "green" if change > 0 else "red"
			feedback += "[color=%s]%s %s%d[/color]\n" % [color, stat_name, sign, change]
	
	# 관계도 변화
	if "relationship_change" in activity:
		for person in activity["relationship_change"]:
			var change = activity["relationship_change"][person]
			GameData.change_relationship(person, change)
			
			var person_name = GameData.relationships[person]["title"]
			var sign = "+" if change > 0 else ""
			var color = "green" if change > 0 else "red"
			feedback += "[color=%s]💑 %s %s%d[/color]\n" % [color, person_name, sign, change]
	
	# ToDo 진행
	if "todo_progress" in activity:
		var active_todos = GameData.get_active_todos()
		if not active_todos.is_empty():
			var todo = null
			
			# 선택된 ToDo가 있으면 그것을 처리
			if selected_todo_id >= 0:
				for t in active_todos:
					if t["id"] == selected_todo_id:
						todo = t
						break
			
			# 선택된 게 없으면 첫 번째 항목 처리
			if todo == null:
				todo = active_todos[0]
			
			GameData.update_todo_progress(todo["id"], activity["todo_progress"])
			feedback += "\n[color=cyan]📋 '%s' +%d%%[/color]\n" % [todo["title"], activity["todo_progress"]]
			if todo["progress"] + activity["todo_progress"] >= 100:
				feedback += "[color=yellow]✨ 업무 완료![/color]\n"
				selected_todo_id = -1  # 완료된 할일 선택 해제
	
	# 통계 업데이트
	match activity["type"]:
		"work", "overtime":
			GameData.total_work_done += 1
			if activity["type"] == "overtime":
				GameData.total_overtime += 1
		"training", "study":
			GameData.total_training += 1
		"vacation", "exercise":
			GameData.total_rest += 1
		"social":
			GameData.total_social_events += 1
	
	# 결과를 오른쪽 패널에 표시
	if activity_result:
		activity_result.text = feedback

func trigger_random_event():
	var event_key = EventManager.get_contextual_event()
	current_event = EventManager.trigger_event(event_key)

func _on_event_triggered(event_data: Dictionary):
	# 이벤트 패널 표시
	event_panel.show()
	event_title.text = event_data["title"]
	event_description.text = event_data["description"]
	event_feedback.text = ""
	event_feedback.hide()
	
	# 기존 선택지 제거
	for child in event_choices.get_children():
		child.queue_free()
	
	# 선택지 버튼 생성
	for i in range(event_data["choices"].size()):
		var choice = event_data["choices"][i]
		var button = Button.new()
		button.text = choice["text"]
		button.custom_minimum_size = Vector2(0, 50)
		button.pressed.connect(_on_choice_selected.bind(event_data["key"], i))
		event_choices.add_child(button)

func _on_choice_selected(event_key: String, choice_index: int):
	# 선택지 버튼 비활성화
	for button in event_choices.get_children():
		button.disabled = true
	
	# 선택 처리
	var result = EventManager.process_choice(event_key, choice_index)
	
	# 피드백 표시
	event_feedback.text = result["feedback"]
	event_feedback.show()
	
	# UI 업데이트
	update_all_ui()
	
	# 닫기 버튼으로 변경
	await get_tree().create_timer(1.0).timeout
	
	var close_button = Button.new()
	close_button.text = "확인"
	close_button.custom_minimum_size = Vector2(0, 50)
	close_button.pressed.connect(_on_event_close)
	
	for child in event_choices.get_children():
		child.queue_free()
	
	event_choices.add_child(close_button)

func _on_event_completed(result: Dictionary):
	pass  # 이미 _on_choice_selected에서 처리됨

func _on_event_close():
	event_panel.hide()
	current_event = null

func get_stat_name(stat: String) -> String:
	var names = {
		"work_skill": "📊 업무능력",
		"social": "💑 대인관계",
		"mental_health": "😊 정신건강",
		"expertise": "🎓 전문성",
		"creativity": "💡 창의성",
		"stress": "😰 스트레스",
		"reputation": "⭐ 평판"
	}
	return names.get(stat, stat)

func format_number(num: int) -> String:
	var str_num = str(num)
	var result = ""
	var count = 0
	for i in range(str_num.length() - 1, -1, -1):
		if count == 3:
			result = "," + result
			count = 0
		result = str_num[i] + result
		count += 1
	return result

func _on_menu_button_pressed():
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_stats_button_pressed():
	show_statistics_dashboard()

func _on_settings_button_pressed():
	show_settings_panel()

# === 통계 대시보드 ===
func show_statistics_dashboard():
	event_panel.show()
	event_title.text = "📊 통계 & 업적"
	
	var stats_text = "[b]=== 플레이 통계 ===[/b]\n\n"
	stats_text += "📅 경과 일수: %d일 (%d년 %d월 %d주)\n" % [
		GameData.total_days_passed,
		GameData.current_year,
		GameData.current_month,
		GameData.current_week
	]
	stats_text += "💼 완료한 업무: %d건\n" % GameData.total_work_done
	stats_text += "💻 야근 횟수: %d회\n" % GameData.total_overtime
	stats_text += "📚 교육 이수: %d회\n" % GameData.total_training
	stats_text += "🏖️ 휴식 활동: %d회\n" % GameData.total_rest
	stats_text += "🍺 친목 활동: %d회\n" % GameData.total_social_events
	stats_text += "⚠️ 번아웃: %d회\n\n" % GameData.burnout_count
	
	stats_text += "[b]=== 플레이 스타일 분석 ===[/b]\n\n"
	
	var total_activities = GameData.total_work_done + GameData.total_rest + GameData.total_social_events
	if total_activities > 0:
		var work_ratio = float(GameData.total_work_done + GameData.total_overtime) / total_activities * 100
		var rest_ratio = float(GameData.total_rest) / total_activities * 100
		var social_ratio = float(GameData.total_social_events) / total_activities * 100
		
		if work_ratio > 60:
			stats_text += "🏢 [b]워커홀릭형[/b] - 일에 집중하는 스타일\n"
		elif rest_ratio > 30:
			stats_text += "😊 [b]워라밸형[/b] - 균형잡힌 생활\n"
		elif social_ratio > 30:
			stats_text += "🎉 [b]소셜형[/b] - 관계 중심적\n"
		else:
			stats_text += "⚖️ [b]균형형[/b] - 조화로운 플레이\n"
		
		stats_text += "업무: %.0f%% | 휴식: %.0f%% | 친목: %.0f%%\n\n" % [work_ratio, rest_ratio, social_ratio]
	
	stats_text += "[b]=== 업적 ===[/b]\n\n"
	
	var achievement_list = [
		{"id": "first_todo_complete", "name": "첫 업무 완료", "icon": "✅"},
		{"id": "perfect_week", "name": "완벽한 한 주", "icon": "🌟"},
		{"id": "workaholic", "name": "워커홀릭 (야근 10회)", "icon": "💼"},
		{"id": "social_butterfly", "name": "소셜 버터플라이", "icon": "🦋"},
		{"id": "expert_path", "name": "전문가의 길 (전문성 90)", "icon": "🎓"},
		{"id": "work_life_master", "name": "워라밸 마스터", "icon": "⚖️"},
		{"id": "no_stress", "name": "스트레스 제로", "icon": "😌"}
	]
	
	for ach in achievement_list:
		var unlocked = GameData.achievements.get(ach["id"], false)
		if unlocked:
			stats_text += "%s [color=yellow]%s[/color]\n" % [ach["icon"], ach["name"]]
		else:
			stats_text += "🔒 %s\n" % ach["name"]
	
	stats_text += "\n[b]=== 해금된 활동 ===[/b]\n\n"
	
	var unlock_list = [
		{"id": "advanced_training", "name": "🎓 고급 교육"},
		{"id": "leadership_workshop", "name": "👔 리더십 워크샵"},
		{"id": "consulting", "name": "💼 외부 컨설팅"},
		{"id": "team_building", "name": "🎉 팀 빌딩 행사"}
	]
	
	for unlock in unlock_list:
		var is_unlocked = GameData.unlocked_activities.get(unlock["id"], false)
		if is_unlocked:
			stats_text += "✅ %s\n" % unlock["name"]
		else:
			stats_text += "🔒 %s\n" % unlock["name"]
	
	event_description.text = stats_text
	event_feedback.hide()
	
	# 닫기 버튼
	for child in event_choices.get_children():
		child.queue_free()
	
	var close_button = Button.new()
	close_button.text = "닫기"
	close_button.custom_minimum_size = Vector2(0, 50)
	close_button.pressed.connect(_on_panel_close)
	event_choices.add_child(close_button)

# === 설정 패널 ===
func show_settings_panel():
	event_panel.show()
	event_title.text = "⚙️ 게임 설정"
	
	var settings_text = "[b]현재 설정[/b]\n\n"
	settings_text += "튜토리얼: %s\n" % ("완료" if GameData.game_settings["tutorial_completed"] else "미완료")
	settings_text += "팁 표시: %s\n" % ("켜짐" if GameData.game_settings["show_tips"] else "꺼짐")
	settings_text += "빠른 진행: %s\n\n" % ("켜짐" if GameData.game_settings["fast_forward"] else "꺼짐")
	
	settings_text += "[b]옵션[/b]\n\n"
	settings_text += "아래 버튼으로 설정을 변경하세요."
	
	event_description.text = settings_text
	event_feedback.hide()
	
	# 설정 버튼들
	for child in event_choices.get_children():
		child.queue_free()
	
	# 팁 토글
	var tips_button = Button.new()
	tips_button.text = "💡 팁 표시: %s" % ("끄기" if GameData.game_settings["show_tips"] else "켜기")
	tips_button.custom_minimum_size = Vector2(0, 45)
	tips_button.pressed.connect(_on_toggle_tips)
	event_choices.add_child(tips_button)
	
	# 빠른 진행 토글
	var ff_button = Button.new()
	ff_button.text = "⏩ 빠른 진행: %s" % ("끄기" if GameData.game_settings["fast_forward"] else "켜기")
	ff_button.custom_minimum_size = Vector2(0, 45)
	ff_button.pressed.connect(_on_toggle_fast_forward)
	event_choices.add_child(ff_button)
	
	# 튜토리얼 재시작
	var tutorial_button = Button.new()
	tutorial_button.text = "📚 튜토리얼 다시보기"
	tutorial_button.custom_minimum_size = Vector2(0, 45)
	tutorial_button.pressed.connect(_on_restart_tutorial)
	event_choices.add_child(tutorial_button)
	
	# 닫기
	var close_button = Button.new()
	close_button.text = "닫기"
	close_button.custom_minimum_size = Vector2(0, 45)
	close_button.pressed.connect(_on_panel_close)
	event_choices.add_child(close_button)

func _on_toggle_tips():
	GameData.game_settings["show_tips"] = !GameData.game_settings["show_tips"]
	show_settings_panel()

func _on_toggle_fast_forward():
	GameData.game_settings["fast_forward"] = !GameData.game_settings["fast_forward"]
	show_settings_panel()

func _on_restart_tutorial():
	GameData.game_settings["tutorial_completed"] = false
	event_panel.hide()
	start_tutorial()

func _on_panel_close():
	event_panel.hide()

# === 경연대회 알림 ===
func show_competition_notification():
	var comp = GameData.get_current_competition()
	
	event_panel.show()
	event_title.text = "🏆 사내 경연대회 개최!"
	
	var desc = "[center][b]%s[/b][/center]\n\n" % comp["name"]
	desc += "%s\n\n" % comp["description"]
	desc += "이번 달에 경연대회가 열립니다!\n"
	desc += "참가하시겠습니까?\n\n"
	desc += "[color=yellow]💡 Tip: 능력치를 높여서 참가하면\n"
	desc += "더 좋은 결과를 얻을 수 있습니다![/color]"
	
	event_description.text = desc
	event_feedback.hide()
	
	# 버튼
	for child in event_choices.get_children():
		child.queue_free()
	
	var view_button = Button.new()
	view_button.text = "📋 자세히 보기"
	view_button.custom_minimum_size = Vector2(0, 50)
	view_button.pressed.connect(_on_view_competition)
	event_choices.add_child(view_button)
	
	var later_button = Button.new()
	later_button.text = "나중에"
	later_button.custom_minimum_size = Vector2(0, 50)
	later_button.pressed.connect(_on_panel_close)
	event_choices.add_child(later_button)

func _on_view_competition():
	get_tree().change_scene_to_file("res://scenes/Competition.tscn")

# === 의상실 시스템 ===
func _on_wardrobe_button_pressed():
	show_wardrobe()

func show_wardrobe():
	event_panel.show()
	event_title.text = "👔 의상실"
	
	var desc = "[center][b]보유 의상[/b][/center]\n\n"
	
	for outfit_id in GameData.wardrobe["owned_outfits"]:
		if outfit_id in GameData.outfit_data:
			var outfit = GameData.outfit_data[outfit_id]
			var is_current = (outfit_id == GameData.wardrobe["current_outfit"])
			
			if is_current:
				desc += "[color=yellow]✓ [b]%s[/b] (착용 중)[/color]\n" % outfit["name"]
			else:
				desc += "○ %s\n" % outfit["name"]
			
			desc += "   %s\n" % outfit["description"]
			
			if outfit["bonus"]:
				desc += "   보너스: "
				for stat in outfit["bonus"]:
					desc += "%s +%d " % [stat, outfit["bonus"][stat]]
				desc += "\n"
			desc += "\n"
	
	event_description.text = desc
	event_feedback.hide()
	
	# 의상 변경 버튼들
	for child in event_choices.get_children():
		child.queue_free()
	
	for outfit_id in GameData.wardrobe["owned_outfits"]:
		if outfit_id == GameData.wardrobe["current_outfit"]:
			continue  # 이미 착용 중
		
		var button = Button.new()
		button.text = "착용: %s" % GameData.outfit_data[outfit_id]["name"]
		button.custom_minimum_size = Vector2(0, 45)
		button.pressed.connect(_on_equip_outfit.bind(outfit_id))
		event_choices.add_child(button)
	
	var close_button = Button.new()
	close_button.text = "닫기"
	close_button.custom_minimum_size = Vector2(0, 45)
	close_button.pressed.connect(_on_panel_close)
	event_choices.add_child(close_button)

func _on_equip_outfit(outfit_id: String):
	if GameData.equip_outfit(outfit_id):
		update_all_ui()
		show_wardrobe()  # 갱신

# === 튜토리얼 시스템 ===
func start_tutorial():
	tutorial_step = 1
	show_tutorial_message()

func show_tutorial_message():
	var messages = {
		1: {
			"title": "📚 튜토리얼 - 게임 소개",
			"description": "환영합니다! 이 게임은 3년간의 신입사원 생활을 시뮬레이션합니다.\n\n왼쪽에서 능력치와 관계도를 확인하고,\n가운데에서 할 일과 활동을 선택합니다.\n\n[b]다음을 눌러 계속[/b]"
		},
		2: {
			"title": "⏰ 시간 시스템",
			"description": "하루는 오전/오후/퇴근후 3개 타임으로 구성됩니다.\n시간대마다 다른 활동을 할 수 있습니다.\n\n매일 밤 에너지가 완전히 회복됩니다!\n\n[b]다음을 눌러 계속[/b]"
		},
		3: {
			"title": "⚡ 에너지 시스템",
			"description": "활동을 하면 에너지를 소비합니다.\n에너지가 부족하면 활동 효율이 감소합니다!\n\n에너지 <30%: 효율 60%\n에너지 <60%: 효율 80%\n\n[b]다음을 눌러 계속[/b]"
		},
		4: {
			"title": "📋 할 일 선택",
			"description": "할 일 목록에서 항목을 클릭하면 선택됩니다.\n업무 처리 활동 시 선택한 항목이 진행됩니다.\n\n선택하지 않으면 가장 위의 항목이 자동으로 처리됩니다.\n\n[b]다음을 눌러 계속[/b]"
		},
		5: {
			"title": "🔓 해금 시스템",
			"description": "능력치가 높아지면 새로운 활동이 해금됩니다!\n\n🎓 고급 교육: 전문성 60+\n👔 리더십: 업무 70+, 대인관계 60+\n💼 컨설팅: 전문성 80+\n🎉 팀 빌딩: 대인관계 80+\n\n[b]다음을 눌러 계속[/b]"
		},
		6: {
			"title": "💡 팁",
			"description": "• 정신건강과 스트레스를 잘 관리하세요\n• 관계도도 중요합니다\n• 마감을 지키면 평판이 올라갑니다\n• 에너지가 낮을 때는 휴식을 취하세요\n\n[b]시작하기[/b]"
		}
	}
	
	if tutorial_step in messages:
		var msg = messages[tutorial_step]
		event_panel.show()
		event_title.text = msg["title"]
		event_description.text = msg["description"]
		event_feedback.hide()
		
		# 기존 버튼 제거
		for child in event_choices.get_children():
			child.queue_free()
		
		# 다음 버튼
		var next_button = Button.new()
		if tutorial_step == 6:
			next_button.text = "✅ 시작하기!"
		else:
			next_button.text = "➡️ 다음"
		next_button.custom_minimum_size = Vector2(0, 50)
		next_button.pressed.connect(_on_tutorial_next)
		event_choices.add_child(next_button)

func _on_tutorial_next():
	tutorial_step += 1
	if tutorial_step <= 6:
		show_tutorial_message()
	else:
		GameData.game_settings["tutorial_completed"] = true
		event_panel.hide()
		activity_result.text = "튜토리얼 완료! 이제 게임을 시작하세요!\n\n💡 Tip: 첫 할일부터 처리해보세요!"

# === 해금 알림 ===
func check_and_show_unlocks():
	var newly_unlocked = []
	
	if GameData.stats["expertise"] >= 60 and not GameData.unlocked_activities["advanced_training"]:
		newly_unlocked.append("🎓 고급 교육이 해금되었습니다!")
	
	if GameData.stats["work_skill"] >= 70 and GameData.stats["social"] >= 60 and not GameData.unlocked_activities["leadership_workshop"]:
		newly_unlocked.append("👔 리더십 워크샵이 해금되었습니다!")
	
	if GameData.stats["expertise"] >= 80 and not GameData.unlocked_activities["consulting"]:
		newly_unlocked.append("💼 외부 컨설팅이 해금되었습니다!")
	
	if GameData.stats["social"] >= 80 and not GameData.unlocked_activities["team_building"]:
		newly_unlocked.append("🎉 팀 빌딩 행사가 해금되었습니다!")
	
	if not newly_unlocked.is_empty() and not showing_unlock_message:
		showing_unlock_message = true
		var unlock_text = "[color=yellow][b]🎉 새로운 활동 해금![/b][/color]\n\n"
		for unlock in newly_unlocked:
			unlock_text += "✨ " + unlock + "\n"
		unlock_text += "\n활동 선택 메뉴에서 확인하세요!"
		
		activity_result.text = unlock_text
		showing_unlock_message = false
