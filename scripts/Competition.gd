extends Control

@onready var competition_name = $Panel/VBoxContainer/CompetitionName
@onready var description = $Panel/VBoxContainer/Description
@onready var criteria_list = $Panel/VBoxContainer/InfoContainer/LeftInfo/CriteriaList
@onready var requirements = $Panel/VBoxContainer/InfoContainer/RightInfo/Requirements
@onready var prizes_list = $Panel/VBoxContainer/PrizesList
@onready var participate_button = $Panel/VBoxContainer/ButtonContainer/ParticipateButton

func _ready():
	display_competition_info()

func display_competition_info():
	var comp = GameData.get_current_competition()
	
	# 대회 이름
	competition_name.text = comp["name"]
	description.text = comp["description"]
	
	# 심사 기준
	var criteria_text = ""
	var stat_names = {
		"work_skill": "📊 업무능력",
		"social": "💑 대인관계",
		"expertise": "🎓 전문성",
		"creativity": "💡 창의성",
		"reputation": "⭐ 평판"
	}
	
	for stat in comp["weights"]:
		var weight = comp["weights"][stat] * 100
		var name = stat_names.get(stat, stat)
		criteria_text += "• %s: %.0f%%\n" % [name, weight]
	
	criteria_list.text = criteria_text
	
	# 참가 조건
	var req_text = ""
	req_text += "💰 참가비: %s원\n" % format_number(comp["entry_fee"])
	req_text += "⚡ 소모 에너지: %d\n" % comp["energy_cost"]
	req_text += "😰 스트레스: +15\n"
	req_text += "📅 준비 기간: %d주\n" % comp["preparation_weeks"]
	req_text += "\n예상 참가자: 약 20명\n"
	req_text += "난이도: ⭐⭐⭐☆☆"
	
	requirements.text = req_text
	
	# 시상 내역
	var prizes_text = ""
	prizes_text += "[b]🥇 1등 (금상)[/b]\n"
	prizes_text += "  • 정장 세트 (업무능력 +5, 평판 +3)\n"
	prizes_text += "  • 상금 500,000원\n"
	prizes_text += "  • 평판 +20, 신뢰도 +15\n\n"
	
	prizes_text += "[b]🥈 2등 (은상)[/b]\n"
	prizes_text += "  • 스마트 캐주얼 (창의성 +5, 정신건강 +5)\n"
	prizes_text += "  • 상금 300,000원\n"
	prizes_text += "  • 평판 +15, 신뢰도 +10\n\n"
	
	prizes_text += "[b]🥉 3등 (동상)[/b]\n"
	prizes_text += "  • 명품 시계 (평판 +5, 업무능력 +3)\n"
	prizes_text += "  • 상금 100,000원\n"
	prizes_text += "  • 평판 +10, 신뢰도 +5\n\n"
	
	prizes_text += "[b]🎖️ 4-5등 (장려상)[/b]\n"
	prizes_text += "  • 액세서리 (다양한 보너스)\n"
	prizes_text += "  • 상금 50,000원\n"
	prizes_text += "  • 평판 +5, 신뢰도 +3"
	
	prizes_list.text = prizes_text
	
	# 참가 가능 여부 체크
	if GameData.money < comp["entry_fee"]:
		participate_button.disabled = true
		participate_button.text = "❌ 참가비 부족"
	elif GameData.stats["energy"] < comp["energy_cost"]:
		participate_button.disabled = true
		participate_button.text = "❌ 에너지 부족"

func _on_participate_pressed():
	# 경연대회 참가
	var result = GameData.participate_competition()
	
	# 결과 화면으로 전환
	get_tree().change_scene_to_file("res://scenes/CompetitionResult.tscn")

func _on_decline_pressed():
	# 참가 포기
	get_tree().change_scene_to_file("res://scenes/GameMain.tscn")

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
