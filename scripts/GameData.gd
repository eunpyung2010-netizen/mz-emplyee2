extends Node

# 게임 전역 데이터 관리 (V2 - 대폭 확장)

# === 플레이어 기본 정보 ===
var employee_name = "김신입"
var employee_gender = "male"  # male or female
var job_title = "사원"
var department = "기획팀"

# === 능력치 ===
var stats = {
	"work_skill": 30,      # 업무 능력
	"social": 30,          # 대인 관계
	"mental_health": 70,   # 정신 건강
	"expertise": 20,       # 전문성
	"creativity": 25,      # 창의성
	"stress": 30,          # 스트레스 (새로 추가)
	"reputation": 50,      # 평판 (새로 추가)
	"energy": 100          # 에너지 시스템 (새로 추가)
}

# === 해금 시스템 ===
var unlocked_activities = {
	"advanced_training": false,  # 고급 교육 (전문성 60+)
	"leadership_workshop": false, # 리더십 워크샵 (업무능력 70+, 대인관계 60+)
	"consulting": false,          # 외부 컨설팅 (전문성 80+)
	"team_building": false        # 팀 빌딩 행사 (대인관계 80+)
}

# === 업적 시스템 ===
var achievements = {
	"first_todo_complete": false,
	"perfect_week": false,        # 일주일 간 모든 할일 완료
	"workaholic": false,          # 야근 10회
	"social_butterfly": false,    # 모든 관계도 70 이상
	"expert_path": false,         # 전문성 90 이상
	"work_life_master": false,    # 정신건강 80 이상 유지 30일
	"no_stress": false            # 스트레스 20 이하 유지 7일
}

# === 게임 설정 ===
var game_settings = {
	"tutorial_completed": false,
	"fast_forward": false,        # 빠른 진행 모드
	"show_tips": true,            # 팁 표시
	"auto_save": true
}

# === 시간 관리 ===
var current_year = 1
var current_month = 1
var current_week = 1
var current_day = 1  # 1-5 (월-금)
var current_time_slot = "morning"  # morning, afternoon, evening
var total_days_passed = 0

# === 경제 ===
var money = 1000000
var monthly_salary = 2500000

# === 관계도 시스템 ===
var relationships = {
	"boss": {
		"name": "박부장",
		"level": 50,
		"title": "부장님",
		"personality": "strict",  # strict, friendly, neutral
		"trust": 50  # 신뢰도 시스템 (0-100)
	},
	"senior": {
		"name": "이과장",
		"level": 50,
		"title": "선배",
		"personality": "demanding"
	},
	"colleague": {
		"name": "최대리",
		"level": 50,
		"title": "동료",
		"personality": "friendly"
	},
	"mentor": {
		"name": "정차장",
		"level": 50,
		"title": "멘토",
		"personality": "supportive"
	}
}

# === 신뢰도 & 목표 시스템 ===
var boss_trust = 50  # 부장 신뢰도 (0-100)
var trust_level = 1  # 신뢰 레벨 (1-5)
var current_monthly_goals = []  # 이번 달 목표
var monthly_goal_results = []  # 월별 목표 달성 기록

# === 보상 아이템 시스템 ===
var items = {
	"rest_ticket": 0,      # 2시간 휴식권
	"goal_adjust": 0,      # 목표 조정권
	"energy_drink": 0,     # 에너지 드링크
	"stress_relief": 0     # 스트레스 해소권
}

# === 의상(아바타) 시스템 ===
var wardrobe = {
	"current_outfit": "basic",  # 현재 착용 의상
	"owned_outfits": ["basic"],  # 보유 의상 목록
}

var outfit_data = {
	"basic": {
		"name": "기본 의상",
		"description": "평범한 업무복",
		"bonus": {}
	},
	"formal_suit": {
		"name": "정장 세트",
		"description": "고급스러운 정장",
		"bonus": {"work_skill": 5, "reputation": 3}
	},
	"casual_style": {
		"name": "스마트 캐주얼",
		"description": "편안하면서 세련된 옷",
		"bonus": {"creativity": 5, "mental_health": 5}
	},
	"sporty_wear": {
		"name": "스포츠 의상",
		"description": "활동적인 운동복",
		"bonus": {"energy": 10, "stress": -5}
	},
	"luxury_watch": {
		"name": "명품 시계",
		"description": "시간 관리의 상징",
		"bonus": {"reputation": 5, "work_skill": 3}
	},
	"designer_bag": {
		"name": "디자이너 가방",
		"description": "세련된 가방",
		"bonus": {"social": 5, "reputation": 3}
	},
	"tech_glasses": {
		"name": "스마트 안경",
		"description": "기술적인 이미지",
		"bonus": {"expertise": 5, "work_skill": 3}
	}
}

# === 경연대회 시스템 ===
var competition_history = []  # 참가 기록
var next_competition_month = 3  # 다음 대회 월 (3, 6, 9, 12)
var competition_participated = false  # 이번 분기 참가 여부

var competition_types = {
	"q1": {  # 1분기 (3월)
		"name": "💡 아이디어 공모전",
		"description": "창의적인 업무 개선 아이디어를 제안합니다",
		"weights": {
			"creativity": 0.4,
			"expertise": 0.3,
			"work_skill": 0.2,
			"social": 0.1
		},
		"entry_fee": 50000,
		"energy_cost": 40,
		"preparation_weeks": 2
	},
	"q2": {  # 2분기 (6월)
		"name": "🎤 프레젠테이션 대회",
		"description": "프로젝트 성과를 발표합니다",
		"weights": {
			"social": 0.35,
			"work_skill": 0.35,
			"expertise": 0.2,
			"creativity": 0.1
		},
		"entry_fee": 50000,
		"energy_cost": 35,
		"preparation_weeks": 2
	},
	"q3": {  # 3분기 (9월)
		"name": "🏅 업무 우수상",
		"description": "탁월한 업무 실적을 겨룹니다",
		"weights": {
			"work_skill": 0.4,
			"expertise": 0.3,
			"reputation": 0.2,
			"creativity": 0.1
		},
		"entry_fee": 50000,
		"energy_cost": 30,
		"preparation_weeks": 2
	},
	"q4": {  # 4분기 (12월)
		"name": "🎭 종합 역량 평가",
		"description": "연말 종합 평가 대회",
		"weights": {
			"work_skill": 0.25,
			"social": 0.25,
			"expertise": 0.25,
			"creativity": 0.25
		},
		"entry_fee": 100000,
		"energy_cost": 50,
		"preparation_weeks": 3
	}
}

var competition_prizes = {
	1: {  # 1등
		"outfit": "formal_suit",
		"money": 500000,
		"reputation": 20,
		"trust": 15,
		"title": "🥇 1등 (금상)"
	},
	2: {  # 2등
		"outfit": "casual_style",
		"money": 300000,
		"reputation": 15,
		"trust": 10,
		"title": "🥈 2등 (은상)"
	},
	3: {  # 3등
		"outfit": "luxury_watch",
		"money": 100000,
		"reputation": 10,
		"trust": 5,
		"title": "🥉 3등 (동상)"
	},
	4: {  # 4등 (장려상)
		"outfit": "designer_bag",
		"money": 50000,
		"reputation": 5,
		"trust": 3,
		"title": "🎖️ 장려상"
	},
	5: {  # 5등 (장려상)
		"outfit": "tech_glasses",
		"money": 50000,
		"reputation": 5,
		"trust": 3,
		"title": "🎖️ 장려상"
	}
}

# === 주간 스케줄 시스템 ===
var weekly_schedule = {
	"todos": [],           # 이번 주 할 일 목록
	"priority_allocation": {},  # 각 todo별 에너지 배분 (%)
	"lunch_activity": "",  # 점심시간 활동
	"evening_activity": "",  # 퇴근 후 활동
	"week_day": 1,         # 현재 주의 몇 번째 날 (1-5)
	"is_simulating": false  # 주간 시뮬레이션 중인지
}

# === ToDo 시스템 ===
var todo_list = []
# ToDo 구조: {
#   "id": int,
#   "title": String,
#   "description": String,
#   "priority": String,  # urgent, important, normal
#   "deadline_day": int,
#   "progress": int (0-100),
#   "difficulty": int (1-5),
#   "assigned_by": String,
#   "completed": bool
# }

var next_todo_id = 1

# === 이벤트 기록 ===
var events_history = []
var event_responses = []

# === 통계 ===
var total_work_done = 0
var total_overtime = 0
var total_rest = 0
var total_training = 0
var total_social_events = 0
var burnout_count = 0
var late_count = 0
var refused_count = 0

# === 개인 일정 ===
var personal_schedule = []  # 개인 약속들

# === 게임 진행 상태 ===
var max_years = 3
var game_phase = "tutorial"  # tutorial, working, ending

func _ready():
	pass

# === 시간 진행 ===
func advance_time():
	if current_time_slot == "morning":
		current_time_slot = "afternoon"
	elif current_time_slot == "afternoon":
		current_time_slot = "evening"
	else:  # evening
		advance_day()

func advance_day():
	current_day += 1
	total_days_passed += 1
	current_time_slot = "morning"
	
	if current_day > 5:  # 주말
		advance_week()
	
	# 일일 회복
	change_stat("mental_health", 5)
	change_stat("stress", -5)
	change_stat("energy", 100)  # 매일 아침 에너지 완전 회복
	
	# 스트레스가 높으면 건강 감소
	if stats["stress"] > 70:
		change_stat("mental_health", -10)
		if stats["mental_health"] < 30:
			burnout_count += 1
	
	# 해금 시스템 체크
	check_unlocks()
	
	# 업적 체크
	check_achievements()

func advance_week():
	current_week += 1
	current_day = 1
	
	if current_week > 4:
		advance_month()
	
	# 주급(?) 아니고 주간 보너스 개념
	# 주간 ToDo 자동 생성
	generate_weekly_todos()

func advance_month():
	current_month += 1
	current_week = 1
	
	if current_month > 12:
		current_month = 1
		current_year += 1
	
	# 월급 지급
	money += monthly_salary
	
	# 월간 평가
	evaluate_monthly_performance()

# === 능력치 관리 ===
func change_stat(stat_name: String, amount: int):
	if stat_name in stats:
		stats[stat_name] = clamp(stats[stat_name] + amount, 0, 100)

func get_stat(stat_name: String) -> int:
	return stats.get(stat_name, 0)

# === 관계도 관리 ===
func change_relationship(person: String, amount: int):
	if person in relationships:
		relationships[person]["level"] = clamp(relationships[person]["level"] + amount, 0, 100)

func get_relationship_level(person: String) -> int:
	if person in relationships:
		return relationships[person]["level"]
	return 50

func get_relationship_status(person: String) -> String:
	var level = get_relationship_level(person)
	if level >= 80:
		return "매우 좋음"
	elif level >= 60:
		return "좋음"
	elif level >= 40:
		return "보통"
	elif level >= 20:
		return "나쁨"
	else:
		return "매우 나쁨"

# === ToDo 관리 ===
func add_todo(title: String, description: String, priority: String, deadline_days: int, difficulty: int, assigned_by: String = ""):
	var todo = {
		"id": next_todo_id,
		"title": title,
		"description": description,
		"priority": priority,
		"deadline_day": total_days_passed + deadline_days,
		"progress": 0,
		"difficulty": difficulty,
		"assigned_by": assigned_by,
		"completed": false,
		"created_day": total_days_passed
	}
	todo_list.append(todo)
	next_todo_id += 1
	return todo

func complete_todo(todo_id: int):
	for todo in todo_list:
		if todo["id"] == todo_id and not todo["completed"]:
			todo["completed"] = true
			todo["progress"] = 100
			
			# 보상 (증가됨)
			var difficulty = todo["difficulty"]
			change_stat("work_skill", difficulty * 3)  # 2 → 3
			change_stat("expertise", difficulty * 2)   # 1 → 2
			change_stat("reputation", 3)               # 추가
			
			# 제 시간에 완료했는지 체크
			if total_days_passed <= todo["deadline_day"]:
				change_stat("reputation", 8)  # 5 → 8
				if todo["assigned_by"] != "":
					change_relationship(todo["assigned_by"], 8)  # 5 → 8
			
			total_work_done += 1
			return true
	return false

func update_todo_progress(todo_id: int, progress_amount: int):
	for todo in todo_list:
		if todo["id"] == todo_id and not todo["completed"]:
			todo["progress"] = min(100, todo["progress"] + progress_amount)
			if todo["progress"] >= 100:
				complete_todo(todo_id)
			return true
	return false

func get_active_todos() -> Array:
	var active = []
	for todo in todo_list:
		if not todo["completed"]:
			active.append(todo)
	return active

func get_overdue_todos() -> Array:
	var overdue = []
	for todo in todo_list:
		if not todo["completed"] and total_days_passed > todo["deadline_day"]:
			overdue.append(todo)
	return overdue

func generate_weekly_todos():
	# 주간 기본 업무 생성 (2개로 줄임)
	var weekly_tasks = [
		{"title": "주간 보고서 작성", "desc": "이번 주 업무 내용 정리", "priority": "important", "days": 5, "diff": 2},
		{"title": "팀 회의 준비", "desc": "회의 자료 준비 및 검토", "priority": "normal", "days": 4, "diff": 2},
	]
	
	# 30% 확률로 1개 추가 (이전 50%에서 줄임)
	if randf() > 0.7:
		var extra_tasks = [
			{"title": "선배 업무 지원", "desc": "선배가 도움을 요청함", "priority": "normal", "days": 4, "diff": 1},
			{"title": "교육 이수", "desc": "필수 교육 과정 수강", "priority": "normal", "days": 5, "diff": 1},
			{"title": "문서 정리", "desc": "부서 문서 정리 및 아카이빙", "priority": "normal", "days": 5, "diff": 1},
		]
		weekly_tasks.append(extra_tasks[randi() % extra_tasks.size()])
	
	for task in weekly_tasks:
		add_todo(task["title"], task["desc"], task["priority"], task["days"], task["diff"], "boss")

# === 월간 평가 ===
func evaluate_monthly_performance():
	var score = 0
	
	# 완료한 업무 수
	score += total_work_done * 5
	
	# 능력치 평가
	score += stats["work_skill"] / 2
	score += stats["reputation"] / 3
	
	# 관계도 평가
	for person in relationships:
		score += relationships[person]["level"] / 10
	
	# 지각, 거절 등 감점
	score -= late_count * 10
	score -= burnout_count * 20
	
	# 승진 또는 보너스
	if score > 300 and current_year >= 2:
		job_title = "대리"
		monthly_salary += 500000

# === 돈 관리 ===
func spend_money(amount: int) -> bool:
	if money >= amount:
		money -= amount
		return true
	return false

func earn_money(amount: int):
	money += amount

# === 캐릭터 상태 ===
func get_character_mood() -> String:
	var mental = stats["mental_health"]
	var stress = stats["stress"]
	
	if mental < 30 or stress > 70:
		return "exhausted"  # 지침
	elif mental < 50 or stress > 50:
		return "tired"  # 피곤
	elif mental > 70 and stress < 30:
		return "happy"  # 행복
	else:
		return "normal"  # 보통

# === 게임 종료 조건 ===
func check_game_end() -> bool:
	# 3년 경과
	if current_year > max_years:
		return true
	
	# 번아웃 3회 이상
	if burnout_count >= 3:
		return true
	
	# 정신건강 매우 낮음
	if stats["mental_health"] < 10:
		return true
	
	return false

# === 엔딩 결정 ===
func determine_ending() -> String:
	# 번아웃 엔딩
	if burnout_count >= 3 or stats["mental_health"] < 20:
		return "burnout"
	
	# 해고 엔딩 (평판이 너무 낮음)
	if stats["reputation"] < 20:
		return "fired"
	
	# 전문가 엔딩
	if stats["expertise"] >= 80 and stats["work_skill"] >= 75:
		return "expert"
	
	# 리더 엔딩
	if stats["social"] >= 80 and stats["work_skill"] >= 70 and get_relationship_level("boss") >= 80:
		return "leader"
	
	# 이직 성공 엔딩
	if stats["expertise"] >= 70 and stats["reputation"] >= 70 and total_work_done >= 50:
		return "career_change"
	
	# 워라밸 엔딩
	if stats["mental_health"] >= 80 and total_rest >= 30 and total_overtime < 20:
		return "work_life_balance"
	
	# 인기 스타 엔딩
	if stats["social"] >= 85:
		var avg_relationship = 0
		for person in relationships:
			avg_relationship += relationships[person]["level"]
		avg_relationship /= relationships.size()
		if avg_relationship >= 75:
			return "social_star"
	
	# 평범한 엔딩
	return "normal"

# === 게임 초기화 ===
func reset_game():
	employee_name = "김신입"
	employee_gender = "male"
	job_title = "사원"
	department = "기획팀"
	
	stats = {
		"work_skill": 30,
		"social": 30,
		"mental_health": 70,
		"expertise": 20,
		"creativity": 25,
		"stress": 30,
		"reputation": 50,
		"energy": 100
	}
	
	unlocked_activities = {
		"advanced_training": false,
		"leadership_workshop": false,
		"consulting": false,
		"team_building": false
	}
	
	achievements = {
		"first_todo_complete": false,
		"perfect_week": false,
		"workaholic": false,
		"social_butterfly": false,
		"expert_path": false,
		"work_life_master": false,
		"no_stress": false
	}
	
	game_settings = {
		"tutorial_completed": false,
		"fast_forward": false,
		"show_tips": true,
		"auto_save": true
	}
	
	current_year = 1
	current_month = 1
	current_week = 1
	current_day = 1
	current_time_slot = "morning"
	total_days_passed = 0
	
	money = 1000000
	
	relationships = {
		"boss": {"name": "박부장", "level": 50, "title": "부장님", "personality": "strict", "trust": 50},
		"senior": {"name": "이과장", "level": 50, "title": "선배", "personality": "demanding"},
		"colleague": {"name": "최대리", "level": 50, "title": "동료", "personality": "friendly"},
		"mentor": {"name": "정차장", "level": 50, "title": "멘토", "personality": "supportive"}
	}
	
	boss_trust = 50
	trust_level = 1
	current_monthly_goals = []
	monthly_goal_results = []
	
	items = {
		"rest_ticket": 0,
		"goal_adjust": 0,
		"energy_drink": 0,
		"stress_relief": 0
	}
	
	weekly_schedule = {
		"todos": [],
		"priority_allocation": {},
		"lunch_activity": "",
		"evening_activity": "",
		"week_day": 1,
		"is_simulating": false
	}
	
	wardrobe = {
		"current_outfit": "basic",
		"owned_outfits": ["basic"]
	}
	
	competition_history = []
	next_competition_month = 3
	competition_participated = false
	
	todo_list = []
	next_todo_id = 1
	events_history = []
	event_responses = []
	
	total_work_done = 0
	total_overtime = 0
	total_rest = 0
	total_training = 0
	total_social_events = 0
	burnout_count = 0
	late_count = 0
	refused_count = 0
	
	game_phase = "tutorial"

# === 해금 시스템 ===
func check_unlocks():
	# 고급 교육 해금
	if stats["expertise"] >= 60 and not unlocked_activities["advanced_training"]:
		unlocked_activities["advanced_training"] = true
	
	# 리더십 워크샵 해금
	if stats["work_skill"] >= 70 and stats["social"] >= 60 and not unlocked_activities["leadership_workshop"]:
		unlocked_activities["leadership_workshop"] = true
	
	# 외부 컨설팅 해금
	if stats["expertise"] >= 80 and not unlocked_activities["consulting"]:
		unlocked_activities["consulting"] = true
	
	# 팀 빌딩 해금
	if stats["social"] >= 80 and not unlocked_activities["team_building"]:
		unlocked_activities["team_building"] = true

func is_activity_unlocked(activity_id: String) -> bool:
	return unlocked_activities.get(activity_id, false)

# === 업적 시스템 ===
func check_achievements():
	# 소셜 버터플라이
	if not achievements["social_butterfly"]:
		var all_high = true
		for person in relationships:
			if relationships[person]["level"] < 70:
				all_high = false
				break
		if all_high:
			achievements["social_butterfly"] = true
	
	# 워커홀릭
	if total_overtime >= 10 and not achievements["workaholic"]:
		achievements["workaholic"] = true
	
	# 전문가 경로
	if stats["expertise"] >= 90 and not achievements["expert_path"]:
		achievements["expert_path"] = true

func unlock_achievement(achievement_id: String):
	if achievement_id in achievements:
		achievements[achievement_id] = true

func get_achievement_progress() -> Dictionary:
	var progress = {}
	progress["first_todo"] = achievements["first_todo_complete"]
	progress["perfect_week"] = achievements["perfect_week"]
	progress["workaholic"] = "%d/10" % min(total_overtime, 10)
	progress["social_butterfly"] = achievements["social_butterfly"]
	progress["expert_path"] = "%d/90" % stats["expertise"]
	return progress

# === 신뢰도 시스템 ===
func change_trust(amount: int):
	boss_trust = clamp(boss_trust + amount, 0, 100)
	update_trust_level()

func update_trust_level():
	if boss_trust >= 90:
		trust_level = 5
	elif boss_trust >= 70:
		trust_level = 4
	elif boss_trust >= 50:
		trust_level = 3
	elif boss_trust >= 30:
		trust_level = 2
	else:
		trust_level = 1

func get_trust_level_name() -> String:
	match trust_level:
		5: return "절대적 신뢰"
		4: return "높은 신뢰"
		3: return "보통"
		2: return "의심"
		_: return "불신"

# === 월간 목표 시스템 ===
func generate_monthly_goals():
	current_monthly_goals = []
	
	# 신뢰 레벨에 따라 목표 난이도 조정
	var base_difficulty = trust_level
	
	# 목표 1: 업무 완료
	var work_goal = {
		"type": "work_completion",
		"title": "업무 완료율 목표",
		"description": "이번 달 할 일을 %d%% 이상 완료하세요" % (60 + base_difficulty * 5),
		"target": 60 + base_difficulty * 5,
		"current": 0,
		"reward_trust": 10 + base_difficulty * 2
	}
	current_monthly_goals.append(work_goal)
	
	# 목표 2: 능력치 향상
	var stat_goals = ["work_skill", "expertise", "social"]
	var chosen_stat = stat_goals[randi() % stat_goals.size()]
	var stat_name_map = {
		"work_skill": "업무능력",
		"expertise": "전문성",
		"social": "대인관계"
	}
	
	var stat_goal = {
		"type": "stat_growth",
		"stat": chosen_stat,
		"title": "%s 성장" % stat_name_map[chosen_stat],
		"description": "%s를 %d 이상으로 올리세요" % [stat_name_map[chosen_stat], stats[chosen_stat] + 5 + base_difficulty * 2],
		"target": stats[chosen_stat] + 5 + base_difficulty * 2,
		"current": stats[chosen_stat],
		"reward_trust": 8 + base_difficulty * 2
	}
	current_monthly_goals.append(stat_goal)
	
	# 목표 3: 추가 업무 (신뢰 레벨 3 이상)
	if trust_level >= 3:
		var extra_goal = {
			"type": "special",
			"title": "특별 프로젝트 참여",
			"description": "고급 교육을 1회 이상 이수하거나 리더십 워크샵 참여",
			"target": 1,
			"current": 0,
			"reward_trust": 15
		}
		current_monthly_goals.append(extra_goal)

func check_monthly_goals():
	# 목표 달성 여부 체크 및 보상
	for goal in current_monthly_goals:
		if goal["current"] >= goal["target"]:
			goal["achieved"] = true
			change_trust(goal["reward_trust"])

# === 아이템 시스템 ===
func use_item(item_id: String) -> bool:
	if items.get(item_id, 0) > 0:
		items[item_id] -= 1
		
		match item_id:
			"rest_ticket":
				change_stat("stress", -30)
				change_stat("mental_health", 20)
				change_stat("energy", 50)
				return true
			"goal_adjust":
				# 목표 조정은 별도 로직에서 처리
				return true
			"energy_drink":
				change_stat("energy", 30)
				return true
			"stress_relief":
				change_stat("stress", -20)
				return true
	return false

func add_item(item_id: String, amount: int = 1):
	if item_id in items:
		items[item_id] += amount

# === 주간 스케줄 시스템 ===
func start_weekly_schedule(schedule_data: Dictionary):
	weekly_schedule = schedule_data
	weekly_schedule["week_day"] = 1
	weekly_schedule["is_simulating"] = true

func advance_work_day():
	# 하루 업무 처리
	weekly_schedule["week_day"] += 1
	
	# 에너지 회복
	change_stat("energy", 100)
	
	if weekly_schedule["week_day"] > 5:
		# 주말 - 주간 완료
		weekly_schedule["is_simulating"] = false
		return true
	return false

func is_week_simulation_active() -> bool:
	return weekly_schedule.get("is_simulating", false)

# === 의상 시스템 ===
func equip_outfit(outfit_id: String) -> bool:
	if outfit_id in wardrobe["owned_outfits"]:
		# 이전 의상 보너스 제거
		var old_outfit = wardrobe["current_outfit"]
		if old_outfit in outfit_data and "bonus" in outfit_data[old_outfit]:
			for stat in outfit_data[old_outfit]["bonus"]:
				change_stat(stat, -outfit_data[old_outfit]["bonus"][stat])
		
		# 새 의상 착용 및 보너스 적용
		wardrobe["current_outfit"] = outfit_id
		if outfit_id in outfit_data and "bonus" in outfit_data[outfit_id]:
			for stat in outfit_data[outfit_id]["bonus"]:
				change_stat(stat, outfit_data[outfit_id]["bonus"][stat])
		
		return true
	return false

func add_outfit(outfit_id: String):
	if outfit_id not in wardrobe["owned_outfits"]:
		wardrobe["owned_outfits"].append(outfit_id)

func get_current_outfit_bonus() -> Dictionary:
	var outfit_id = wardrobe["current_outfit"]
	if outfit_id in outfit_data:
		return outfit_data[outfit_id].get("bonus", {})
	return {}

# === 경연대회 시스템 ===
func check_competition_available() -> bool:
	# 3, 6, 9, 12월에 대회 가능
	if current_month in [3, 6, 9, 12]:
		return not competition_participated
	return false

func get_current_competition() -> Dictionary:
	var quarter = "q1"
	match current_month:
		3: quarter = "q1"
		6: quarter = "q2"
		9: quarter = "q3"
		12: quarter = "q4"
	
	return competition_types[quarter]

func calculate_competition_score() -> float:
	var comp = get_current_competition()
	var score = 0.0
	
	# 능력치 기반 점수 계산
	for stat in comp["weights"]:
		score += stats.get(stat, 0) * comp["weights"][stat]
	
	# 랜덤 요소 추가 (±10%)
	var random_factor = randf_range(0.9, 1.1)
	score *= random_factor
	
	return score

func participate_competition() -> Dictionary:
	var comp = get_current_competition()
	
	# 참가비 및 에너지 소모
	spend_money(comp["entry_fee"])
	change_stat("energy", -comp["energy_cost"])
	change_stat("stress", 15)
	
	# 점수 계산
	var my_score = calculate_competition_score()
	
	# AI 참가자들 점수 생성 (15-25명)
	var num_participants = randi_range(15, 25)
	var participant_scores = []
	
	for i in range(num_participants):
		# AI 점수는 플레이어 점수 ±30% 범위
		var ai_score = my_score * randf_range(0.7, 1.3)
		participant_scores.append(ai_score)
	
	participant_scores.append(my_score)
	participant_scores.sort()
	participant_scores.reverse()  # 내림차순
	
	# 내 등수 찾기
	var my_rank = participant_scores.find(my_score) + 1
	
	# 결과 기록
	var result = {
		"month": current_month,
		"competition": comp["name"],
		"score": my_score,
		"rank": my_rank,
		"total_participants": num_participants + 1,
		"prize": null
	}
	
	# 상품 지급
	if my_rank <= 5:
		var prize = competition_prizes[my_rank]
		result["prize"] = prize
		
		# 의상 지급
		add_outfit(prize["outfit"])
		
		# 보상 지급
		earn_money(prize["money"])
		change_stat("reputation", prize["reputation"])
		change_trust(prize["trust"])
	
	competition_history.append(result)
	competition_participated = true
	
	return result

func reset_competition_participation():
	# 분기 변경 시 호출
	if current_month in [4, 7, 10, 1]:
		competition_participated = false
