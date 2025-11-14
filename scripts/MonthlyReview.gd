extends Control

# 월간 평가 화면
# 한 달 동안의 성과를 종합 평가하고 다음 달 목표를 설정

@onready var month_label = $VBoxContainer/MonthLabel
@onready var overall_rating = $VBoxContainer/OverallRating
@onready var performance_panel = $VBoxContainer/PerformancePanel
@onready var feedback_panel = $VBoxContainer/FeedbackPanel
@onready var stats_changes = $VBoxContainer/StatsChanges
@onready var rewards_panel = $VBoxContainer/RewardsPanel
@onready var next_button = $VBoxContainer/NextButton

var monthly_data = {}

func _ready():
	next_button.pressed.connect(_on_next_pressed)
	display_monthly_review()

func display_monthly_review():
	var game_data = get_node("/root/GameData")
	monthly_data = calculate_monthly_performance(game_data)
	
	# 월 표시
	month_label.text = "📅 %d월 평가" % game_data.current_month
	
	# 종합 평가
	display_overall_rating()
	
	# 성과 요약
	display_performance_summary()
	
	# 동료 피드백
	display_colleague_feedback()
	
	# 능력치 변화
	display_stats_changes()
	
	# 보상 및 해금
	display_rewards()

func calculate_monthly_performance(game_data):
	var data = {}
	
	# 주간 데이터 집계 (최근 4주)
	var recent_weeks = game_data.weekly_history.slice(-4)
	
	var total_completion = 0.0
	var total_work_quality = 0.0
	var total_stress_avg = 0.0
	var total_mental_avg = 0.0
	var event_choices = []
	
	for week in recent_weeks:
		total_completion += week.get("completion_rate", 0.0)
		total_work_quality += week.get("work_quality", 0.0)
		total_stress_avg += week.get("stress_level", 0.0)
		total_mental_avg += week.get("mental_health", 0.0)
		if week.has("event_choices"):
			event_choices.append_array(week.event_choices)
	
	var week_count = float(recent_weeks.size())
	data.avg_completion = total_completion / week_count if week_count > 0 else 0
	data.avg_quality = total_work_quality / week_count if week_count > 0 else 0
	data.avg_stress = total_stress_avg / week_count if week_count > 0 else 0
	data.avg_mental = total_mental_avg / week_count if week_count > 0 else 0
	data.event_choices = event_choices
	
	# 종합 점수 계산
	data.overall_score = calculate_overall_score(data)
	data.rating = get_rating_from_score(data.overall_score)
	data.comment = get_manager_comment(data.rating, data)
	
	# 능력치 증가량 계산
	data.stat_changes = calculate_stat_changes(game_data, data)
	
	# 보상 계산
	data.rewards = calculate_rewards(data)
	
	return data

func calculate_overall_score(data):
	var score = 0.0
	
	# 업무 완료율 (40%)
	score += data.avg_completion * 0.4
	
	# 업무 품질 (30%)
	score += data.avg_quality * 0.3
	
	# 정신건강 (15%)
	score += (data.avg_mental / 100.0) * 0.15
	
	# 스트레스 (15%, 역점수)
	score += (1.0 - data.avg_stress / 100.0) * 0.15
	
	return score * 100.0

func get_rating_from_score(score):
	if score >= 90: return "S"
	elif score >= 80: return "A"
	elif score >= 70: return "B"
	elif score >= 60: return "C"
	elif score >= 50: return "D"
	else: return "F"

func get_manager_comment(rating, data):
	match rating:
		"S":
			return "탁월합니다! 당신은 팀의 롤모델이에요. 계속 이렇게만 해주세요!"
		"A":
			return "훌륭한 성과입니다! 이 페이스를 유지하면 곧 승진도 가능할 것 같아요."
		"B":
			if data.avg_stress > 70:
				return "잘하고 있어요. 다만 스트레스 관리가 필요해 보입니다."
			else:
				return "좋은 성과예요! 조금만 더 집중하면 더 좋은 결과가 나올 거에요."
		"C":
			if data.avg_completion < 60:
				return "업무 완료율이 낮습니다. 우선순위 관리를 개선해보세요."
			else:
				return "평범한 수준입니다. 좀 더 적극적인 자세가 필요해요."
		"D":
			return "걱정입니다. 업무 집중도를 높이고 건강 관리도 신경써주세요."
		"F":
			return "심각한 상황입니다. 면담이 필요할 것 같습니다."
	return ""

func display_overall_rating():
	var rating = monthly_data.rating
	var score = monthly_data.overall_score
	var comment = monthly_data.comment
	
	var stars = get_star_display(rating)
	overall_rating.text = "%s (%.1f점)\n\n%s\n\n💬 %s" % [
		stars, score, get_rating_text(rating), comment
	]
	
	# 등급별 색상
	var color = get_rating_color(rating)
	overall_rating.add_theme_color_override("font_color", color)

func get_star_display(rating):
	match rating:
		"S": return "⭐⭐⭐⭐⭐"
		"A": return "⭐⭐⭐⭐"
		"B": return "⭐⭐⭐"
		"C": return "⭐⭐"
		"D": return "⭐"
		"F": return "💔"
	return ""

func get_rating_text(rating):
	match rating:
		"S": return "최고 우수"
		"A": return "우수"
		"B": return "양호"
		"C": return "보통"
		"D": return "미흡"
		"F": return "매우 미흡"
	return ""

func get_rating_color(rating):
	match rating:
		"S": return Color(1.0, 0.84, 0.0)  # Gold
		"A": return Color(0.0, 0.8, 1.0)   # Cyan
		"B": return Color(0.2, 1.0, 0.2)   # Green
		"C": return Color(1.0, 1.0, 0.0)   # Yellow
		"D": return Color(1.0, 0.5, 0.0)   # Orange
		"F": return Color(1.0, 0.2, 0.2)   # Red
	return Color.WHITE

func display_performance_summary():
	var text = "📊 월간 성과 요약\n\n"
	text += "업무 완료율: %.1f%%\n" % monthly_data.avg_completion
	text += "업무 품질: %.1f점\n" % monthly_data.avg_quality
	text += "평균 스트레스: %.1f\n" % monthly_data.avg_stress
	text += "평균 정신건강: %.1f\n" % monthly_data.avg_mental
	
	# 특별 성취
	var achievements = get_monthly_achievements()
	if achievements.size() > 0:
		text += "\n🏆 특별 성취:\n"
		for ach in achievements:
			text += "  • %s\n" % ach
	
	performance_panel.text = text

func get_monthly_achievements():
	var achievements = []
	var data = monthly_data
	
	if data.avg_completion >= 95:
		achievements.append("완벽주의자: 업무 완료율 95% 이상")
	if data.avg_quality >= 90:
		achievements.append("품질 장인: 높은 업무 품질 유지")
	if data.avg_stress < 30:
		achievements.append("스트레스 마스터: 낮은 스트레스 유지")
	if data.avg_mental >= 80:
		achievements.append("멘탈 갑: 높은 정신건강 유지")
	
	# 이벤트 선택 분석
	var positive_choices = 0
	for choice in data.event_choices:
		if is_positive_choice(choice):
			positive_choices += 1
	
	if positive_choices >= data.event_choices.size() * 0.8:
		achievements.append("현명한 판단: 좋은 선택을 많이 함")
	
	return achievements

func is_positive_choice(choice):
	# 긍정적 선택 판단 (간단히 구현)
	return choice.has("trust_change") and choice.trust_change > 0

func display_colleague_feedback():
	var game_data = get_node("/root/GameData")
	var feedbacks = generate_colleague_feedback(game_data, monthly_data)
	
	var text = "💬 동료 피드백\n\n"
	for fb in feedbacks:
		text += "👤 %s (%s)\n" % [fb.name, fb.title]
		text += "   \"%s\"\n\n" % fb.comment
	
	feedback_panel.text = text

func generate_colleague_feedback(game_data, data):
	var feedbacks = []
	var stats = game_data.stats
	
	# 상사 피드백 (항상 표시)
	var manager_fb = {
		"name": "박과장",
		"title": "직속 상사",
		"comment": get_manager_detailed_comment(data, stats)
	}
	feedbacks.append(manager_fb)
	
	# 동료 피드백 (능력치 기반)
	if stats.interpersonal >= 60:
		var colleague1_fb = {
			"name": "이사원",
			"title": "동기",
			"comment": get_colleague_comment(data, stats, "positive")
		}
		feedbacks.append(colleague1_fb)
	
	if stats.reputation >= 70:
		var colleague2_fb = {
			"name": "최대리",
			"title": "선배",
			"comment": get_senior_comment(data, stats)
		}
		feedbacks.append(colleague2_fb)
	
	# 부정적 피드백 (스트레스 높거나 성과 낮을 때)
	if data.avg_stress > 75 or data.avg_completion < 50:
		var concern_fb = {
			"name": "김팀장",
			"title": "팀장",
			"comment": get_concern_comment(data, stats)
		}
		feedbacks.append(concern_fb)
	
	return feedbacks

func get_manager_detailed_comment(data, stats):
	if data.rating in ["S", "A"]:
		return "이번 달 정말 수고했어요. 다음 분기 프로젝트 리더를 맡아보는 건 어때요?"
	elif data.rating == "B":
		if stats.work_skill < 70:
			return "업무 스킬을 좀 더 키워보면 좋겠어요. 교육 프로그램 신청해볼까요?"
		else:
			return "잘하고 있어요. 이 페이스로 계속 가면 됩니다."
	else:
		return "좀 더 집중이 필요해 보입니다. 무슨 어려움이 있나요?"

func get_colleague_comment(data, stats, type):
	if type == "positive":
		var comments = [
			"같이 일하기 정말 좋아요! 항상 도움 받고 있습니다.",
			"팀워크가 정말 좋으시네요. 덕분에 분위기가 좋아요.",
			"어려울 때마다 도와주셔서 감사해요!"
		]
		return comments[randi() % comments.size()]
	else:
		return "요즘 많이 힘들어 보이는데 괜찮으세요?"

func get_senior_comment(data, stats):
	if stats.expertise >= 70:
		return "전문성이 많이 늘었네요. 후배들한테 좋은 멘토가 되어줘요."
	else:
		return "점점 더 성장하는 게 보여요. 계속 노력하면 좋은 결과 있을 거예요."

func get_concern_comment(data, stats):
	if data.avg_stress > 75:
		return "너무 무리하지 마세요. 건강이 우선입니다."
	else:
		return "업무에 집중하기 어려운 상황인가요? 도움이 필요하면 언제든 말해요."

func display_stats_changes():
	var game_data = get_node("/root/GameData")
	var changes = monthly_data.stat_changes
	
	var text = "📈 능력치 변화\n\n"
	
	for stat_name in changes:
		var change = changes[stat_name]
		var arrow = "↑" if change > 0 else ("↓" if change < 0 else "→")
		var sign = "+" if change > 0 else ""
		var color_code = "[color=green]" if change > 0 else ("[color=red]" if change < 0 else "[color=gray]")
		
		var stat_display = get_stat_display_name(stat_name)
		text += "%s %s: %s%d%s\n" % [
			stat_display, arrow, sign, change, "[/color]"
		]
	
	stats_changes.bbcode_enabled = true
	stats_changes.text = text

func get_stat_display_name(stat_name):
	var names = {
		"work_skill": "📊 업무능력",
		"interpersonal": "💑 대인관계",
		"mental_health": "😊 정신건강",
		"expertise": "🎓 전문성",
		"creativity": "💡 창의성",
		"reputation": "⭐ 평판"
	}
	return names.get(stat_name, stat_name)

func calculate_stat_changes(game_data, data):
	var changes = {}
	
	# 성과 기반 능력치 증가
	var bonus_multiplier = 1.0
	match data.rating:
		"S": bonus_multiplier = 1.5
		"A": bonus_multiplier = 1.3
		"B": bonus_multiplier = 1.0
		"C": bonus_multiplier = 0.7
		"D": bonus_multiplier = 0.5
		"F": bonus_multiplier = 0.3
	
	changes.work_skill = int(5 * bonus_multiplier)
	changes.expertise = int(4 * bonus_multiplier)
	changes.reputation = int(3 * bonus_multiplier)
	
	# 대인관계는 피드백 수에 따라
	changes.interpersonal = int(2 * bonus_multiplier)
	
	# 정신건강과 창의성은 스트레스에 반비례
	if data.avg_stress > 70:
		changes.mental_health = -5
		changes.creativity = -3
	elif data.avg_stress < 40:
		changes.mental_health = int(8 * bonus_multiplier)
		changes.creativity = int(5 * bonus_multiplier)
	else:
		changes.mental_health = int(3 * bonus_multiplier)
		changes.creativity = int(2 * bonus_multiplier)
	
	# 능력치 적용
	apply_stat_changes(game_data, changes)
	
	return changes

func apply_stat_changes(game_data, changes):
	for stat_name in changes:
		var change = changes[stat_name]
		if game_data.stats.has(stat_name):
			game_data.stats[stat_name] = clamp(
				game_data.stats[stat_name] + change,
				0, 100
			)

func display_rewards():
	var rewards = monthly_data.rewards
	var text = "🎁 보상\n\n"
	
	if rewards.money > 0:
		text += "💰 월급: %d원\n" % rewards.money
	
	if rewards.bonus > 0:
		text += "🎉 보너스: %d원\n" % rewards.bonus
	
	if rewards.items.size() > 0:
		text += "\n🎁 획득 아이템:\n"
		for item in rewards.items:
			text += "  • %s\n" % item
	
	if rewards.unlocks.size() > 0:
		text += "\n✨ 새로운 해금:\n"
		for unlock in rewards.unlocks:
			text += "  • %s\n" % unlock
	
	rewards_panel.text = text
	
	# 보상 적용
	var game_data = get_node("/root/GameData")
	game_data.money += rewards.money + rewards.bonus
	
	for item in rewards.items:
		if not game_data.inventory.has(item):
			game_data.inventory[item] = 0
		game_data.inventory[item] += 1

func calculate_rewards(data):
	var rewards = {
		"money": 3000000,  # 기본 월급 300만원
		"bonus": 0,
		"items": [],
		"unlocks": []
	}
	
	# 성과급
	match data.rating:
		"S":
			rewards.bonus = 1000000
			rewards.items.append("🏆 우수사원 트로피")
		"A":
			rewards.bonus = 500000
			rewards.items.append("🎖️ 우수 배지")
		"B":
			rewards.bonus = 200000
	
	# 완료율 보너스
	if data.avg_completion >= 90:
		rewards.items.append("⚡ 에너지 드링크 +3")
	
	# 해금 체크
	var game_data = get_node("/root/GameData")
	
	if game_data.stats.work_skill >= 70 and not game_data.unlocked_activities.has("advanced_training"):
		rewards.unlocks.append("🎓 고급 교육 프로그램")
		game_data.unlocked_activities.append("advanced_training")
	
	if game_data.stats.reputation >= 80 and not game_data.unlocked_activities.has("networking"):
		rewards.unlocks.append("🤝 네트워킹 이벤트")
		game_data.unlocked_activities.append("networking")
	
	return rewards

func _on_next_pressed():
	var game_data = get_node("/root/GameData")
	
	# 다음 달로
	game_data.current_month += 1
	
	# 월간 데이터 저장
	if not game_data.has("monthly_history"):
		game_data.monthly_history = []
	game_data.monthly_history.append(monthly_data)
	
	# 게임 종료 체크 (12개월)
	if game_data.current_month > 12:
		get_tree().change_scene_to_file("res://scenes/Ending.tscn")
	else:
		# 다음 주 계획으로
		get_tree().change_scene_to_file("res://scenes/WeeklySchedule.tscn")
