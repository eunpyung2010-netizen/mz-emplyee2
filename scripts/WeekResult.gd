extends Control

@onready var date_label = $Panel/VBoxContainer/DateLabel
@onready var work_results = $Panel/VBoxContainer/ScrollContainer/ResultContent/WorkSection/WorkResults
@onready var stats_results = $Panel/VBoxContainer/ScrollContainer/ResultContent/StatsSection/StatsResults
@onready var unlocks_results = $Panel/VBoxContainer/ScrollContainer/ResultContent/UnlocksSection/UnlocksResults
@onready var rating_stars = $Panel/VBoxContainer/ScrollContainer/ResultContent/RatingSection/RatingStars
@onready var rating_comment = $Panel/VBoxContainer/ScrollContainer/ResultContent/RatingSection/RatingComment

# 주간 시작 시 능력치 저장용
var stats_before = {}

func _ready():
	display_results()

func display_results():
	# 날짜 표시
	date_label.text = "%d년 %d월 %d주차 결과" % [
		GameData.current_year,
		GameData.current_month,
		GameData.current_week
	]
	
	# 업무 성과
	display_work_results()
	
	# 능력치 변화 (임시로 랜덤 변화 표시)
	display_stats_changes()
	
	# 특별 이벤트
	display_unlocks()
	
	# 평가
	display_rating()

func display_work_results():
	var todos = GameData.weekly_schedule["todos"]
	var completed = 0
	var total = todos.size()
	
	var text = ""
	
	for todo in todos:
		var progress = todo.get("progress", 0)
		if progress >= 100 or todo.get("completed", false):
			text += "✅ [b]%s[/b]: 완료!\n" % todo["title"]
			completed += 1
		elif progress >= 75:
			text += "⚠️ [b]%s[/b]: 95%% (거의 완료)\n" % todo["title"]
		elif progress >= 50:
			text += "🟡 [b]%s[/b]: %d%%\n" % [todo["title"], int(progress)]
		else:
			text += "❌ [b]%s[/b]: %d%% (미완)\n" % [todo["title"], int(progress)]
	
	text += "\n[color=cyan]완료율: %d / %d (%d%%)[/color]" % [
		completed, 
		total, 
		int(float(completed) / total * 100) if total > 0 else 0
	]
	
	work_results.text = text

func display_stats_changes():
	# 주간 능력치 변화 계산 (임시)
	var changes = {
		"work_skill": randi_range(-2, 5),
		"social": randi_range(-2, 4),
		"mental_health": randi_range(-10, 5),
		"expertise": randi_range(0, 3),
		"creativity": randi_range(0, 3),
		"stress": randi_range(-5, 15),
		"reputation": randi_range(-2, 5)
	}
	
	var stat_names = {
		"work_skill": "📊 업무능력",
		"social": "💑 대인관계",
		"mental_health": "😊 정신건강",
		"expertise": "🎓 전문성",
		"creativity": "💡 창의성",
		"stress": "😰 스트레스",
		"reputation": "⭐ 평판"
	}
	
	var text = ""
	
	for stat in changes:
		var change = changes[stat]
		var current = GameData.stats.get(stat, 50)
		var color = "green" if change > 0 else ("red" if change < 0 else "gray")
		var sign = "+" if change > 0 else ""
		
		text += "%s: %d [color=%s](%s%d)[/color]\n" % [
			stat_names[stat],
			current,
			color,
			sign,
			change
		]
		
		# 실제로 적용
		GameData.change_stat(stat, change)
	
	stats_results.text = text

func display_unlocks():
	var text = ""
	var has_special = false
	
	# 해금 체크
	var new_unlocks = []
	
	if GameData.stats["expertise"] >= 60 and not GameData.unlocked_activities["advanced_training"]:
		new_unlocks.append("🎓 고급 교육")
		has_special = true
	
	if GameData.stats["work_skill"] >= 70 and GameData.stats["social"] >= 60 and not GameData.unlocked_activities["leadership_workshop"]:
		new_unlocks.append("👔 리더십 워크샵")
		has_special = true
	
	if new_unlocks.size() > 0:
		text += "[color=yellow][b]🎉 새로운 활동 해금![/b][/color]\n\n"
		for unlock in new_unlocks:
			text += "✨ %s\n" % unlock
	else:
		text += "이번 주는 특별한 일이 없었습니다."
	
	# 경연대회 알림
	if GameData.current_month in [3, 6, 9, 12] and not GameData.competition_participated:
		text += "\n\n[color=cyan]🏆 이번 달 경연대회가 열립니다![/color]"
		has_special = true
	
	unlocks_results.text = text

func display_rating():
	# 평가 계산
	var score = 0
	var todos = GameData.weekly_schedule["todos"]
	var completed = 0
	
	for todo in todos:
		if todo.get("completed", false) or todo.get("progress", 0) >= 100:
			completed += 1
	
	var completion_rate = float(completed) / todos.size() if todos.size() > 0 else 0
	score = int(completion_rate * 100)
	
	# 능력치 보너스
	var mental = GameData.stats.get("mental_health", 70)
	var stress = GameData.stats.get("stress", 30)
	
	if mental < 30:
		score -= 10
	if stress > 70:
		score -= 10
	
	# 별점 계산
	var stars = ""
	var star_count = 0
	
	if score >= 90:
		stars = "⭐⭐⭐⭐⭐"
		star_count = 5
	elif score >= 75:
		stars = "⭐⭐⭐⭐☆"
		star_count = 4
	elif score >= 60:
		stars = "⭐⭐⭐☆☆"
		star_count = 3
	elif score >= 40:
		stars = "⭐⭐☆☆☆"
		star_count = 2
	else:
		stars = "⭐☆☆☆☆"
		star_count = 1
	
	rating_stars.text = stars
	
	# 코멘트
	var comments = {
		5: [
			"\"완벽합니다! 이대로만 가세요!\"",
			"\"정말 훌륭했어요!\"",
			"\"최고의 한 주였습니다!\""
		],
		4: [
			"\"잘했습니다! 조금만 더 힘내요!\"",
			"\"좋은 성과입니다!\"",
			"\"계속 이렇게 해주세요!\""
		],
		3: [
			"\"괜찮았어요. 더 노력해봅시다.\"",
			"\"평균적인 한 주였습니다.\"",
			"\"조금 더 집중해보세요.\""
		],
		2: [
			"\"조금 부족했네요. 힘내세요!\"",
			"\"다음 주는 더 잘할 수 있을 거예요.\"",
			"\"컨디션 관리가 필요해 보입니다.\""
		],
		1: [
			"\"많이 힘들었나봐요. 휴식이 필요합니다.\"",
			"\"무리하지 마세요.\"",
			"\"건강이 최우선입니다.\""
		]
	}
	
	var comment_list = comments.get(star_count, comments[3])
	rating_comment.text = comment_list[randi() % comment_list.size()]

func _on_weekend_pressed():
	# 주말 모험 모드로!
	get_tree().change_scene_to_file("res://scenes/WeekendAdventure.tscn")

func _on_continue_pressed():
	# 주차 진행
	GameData.current_week += 1
	
	# 월 변경 체크 (4주마다)
	if GameData.current_week > 4:
		GameData.current_week = 1
		# 월간 평가 화면으로!
		get_tree().change_scene_to_file("res://scenes/MonthlyReview.tscn")
		return
	
	# 경연대회 체크
	if GameData.check_competition_available():
		get_tree().change_scene_to_file("res://scenes/Competition.tscn")
	else:
		# 다음 주 계획으로
		get_tree().change_scene_to_file("res://scenes/WeeklySchedule.tscn")
