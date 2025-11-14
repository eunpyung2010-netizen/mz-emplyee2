extends Control

@onready var ending_title = $Panel/VBoxContainer/EndingTitle
@onready var ending_description = $Panel/VBoxContainer/EndingDescription
@onready var character_image = $Panel/VBoxContainer/CharacterImage
@onready var final_stats = $Panel/VBoxContainer/ScrollContainer/FinalStats

var endings = {
	"burnout": {
		"title": "🔥 번아웃 엔딩",
		"description": "\"더 이상은... 못하겠어요.\"\n\n과도한 업무와 스트레스로 결국 건강을 해쳤습니다.\n3년을 버티지 못하고 휴직을 신청했습니다.\n\n병원 침대에 누워 생각해봅니다.\n'일도 중요하지만, 내 건강이 최우선이었는데...'\n\n💡 교훈: 번아웃은 회복하는 데 오랜 시간이 걸립니다.\n자신의 한계를 인정하고, 적절히 휴식하는 것이 중요합니다.",
		"color": Color(0.8, 0.2, 0.2)
	},
	"fired": {
		"title": "❌ 해고 엔딩",
		"description": "\"김신입씨, 면담 좀 하시죠.\"\n\n평판이 너무 낮아져 결국 인사 조치를 받게 되었습니다.\n잦은 실수, 낮은 업무 성과, 나쁜 관계...\n\n조직 생활에서 능력만큼 중요한 것들을 놓쳤습니다.\n\n💡 교훈: 실력도 중요하지만, 책임감과 성실함,\n그리고 동료들과의 관계도 매우 중요합니다.",
		"color": Color(0.6, 0.2, 0.2)
	},
	"expert": {
		"title": "🏆 전문가 엔딩",
		"description": "\"이 분야는 김신입... 아니, 김대리에게 물어보세요.\"\n\n뛰어난 실력과 전문성으로 해당 분야의 전문가가 되었습니다!\n3년 만에 부서에서 없어서는 안 될 핵심 인재로 성장했습니다.\n\n다른 부서에서도 당신의 자문을 구하고,\n외부 기관에서도 강의 요청이 들어옵니다.\n\n🎓 당신은 진정한 프로페셔널입니다!",
		"color": Color(1, 0.8, 0.2)
	},
	"leader": {
		"title": "👔 리더 엔딩",
		"description": "\"김대리, 다음 프로젝트 팀장 맡아줄 수 있겠어?\"\n\n탁월한 소통 능력과 업무 역량으로 팀장 발령을 받았습니다!\n사람들과 함께 일하는 능력이 뛰어난 당신은 훌륭한 리더입니다.\n\n팀원들이 당신을 믿고 따르며,\n상사들은 당신에게 중요한 프로젝트를 맡깁니다.\n\n👥 사람이 가장 큰 자산임을 증명했습니다!",
		"color": Color(0.2, 0.5, 0.8)
	},
	"career_change": {
		"title": "🚀 이직 성공 엔딩",
		"description": "\"축하합니다! 저희와 함께 하시겠습니까?\"\n\n축적된 실력과 경험, 그리고 평판으로\n더 나은 조건의 회사에서 스카우트 제의가 왔습니다!\n\n연봉 30% 상승, 더 좋은 근무 환경, 더 도전적인 업무...\n새로운 환경에서 더 큰 도전을 시작합니다!\n\n🌟 변화를 두려워하지 않는 용기가 빛났습니다!",
		"color": Color(0.3, 0.8, 0.5)
	},
	"work_life_balance": {
		"title": "⚖️ 워라밸 마스터 엔딩",
		"description": "\"김대리는 항상 정시 퇴근하는데 일도 잘하더라?\"\n\n일과 삶의 균형을 완벽하게 맞췄습니다!\n건강한 정신과 꾸준한 성장, 모두를 이뤘습니다.\n\n효율적인 업무 처리로 야근 없이도 성과를 내고,\n퇴근 후에는 취미와 자기계발을 즐깁니다.\n\n😊 진정한 행복을 찾은 당신을 축하합니다!",
		"color": Color(0.4, 0.8, 0.4)
	},
	"social_star": {
		"title": "⭐ 인기스타 엔딩",
		"description": "\"김대리 어디갔어? 같이 점심 먹으려고 했는데!\"\n\n부서 내외로 인기가 폭발했습니다!\n모든 사람들과 좋은 관계를 유지하며,\n어디서나 환영받는 직원이 되었습니다.\n\n회식, 동호회, 프로젝트... 어디든 당신을 원합니다.\n때로는 인기가 부담스럽기도 하지만,\n이것도 행복한 고민입니다!\n\n💕 사람들이 당신을 사랑합니다!",
		"color": Color(1, 0.4, 0.7)
	},
	"normal": {
		"title": "😊 평범한 엔딩",
		"description": "\"김대리, 오늘도 수고했어요.\"\n\n특별히 두드러진 점은 없지만, 꾸준히 성장했습니다.\n3년간 묵묵히 자신의 자리를 지켰고,\n조직의 든든한 일원이 되었습니다.\n\n화려하진 않아도, 평범함도 하나의 미덕입니다.\n성실하게 일하고, 동료들과 잘 지내며,\n적당히 쉬고 일하는 삶.\n\n🌱 그것도 충분히 가치있는 인생입니다!",
		"color": Color(0.6, 0.6, 0.6)
	}
}

func _ready():
	var ending_type = GameData.determine_ending()
	var ending = endings[ending_type]
	
	ending_title.text = ending["title"]
	ending_description.text = ending["description"]
	ending_title.modulate = ending["color"]
	
	# 캐릭터 이미지 (안전하게 처리)
	if character_image:
		var mood = "happy" if ending_type in ["expert", "leader", "career_change", "work_life_balance", "social_star"] else "exhausted"
		if ending_type == "normal":
			mood = "normal"
		
		var texture_path = "res://sprites/characters/%s_%s.svg" % [GameData.employee_gender, mood]
		if ResourceLoader.exists(texture_path):
			character_image.texture = load(texture_path)
	else:
		push_warning("character_image node not found")
	
	# 최종 스탯 표시
	var stats_text = "\n=== 최종 능력치 ===\n\n"
	stats_text += "📊 업무 능력: %d\n" % GameData.stats["work_skill"]
	stats_text += "💑 대인 관계: %d\n" % GameData.stats["social"]
	stats_text += "😊 정신 건강: %d\n" % GameData.stats["mental_health"]
	stats_text += "🎓 전문성: %d\n" % GameData.stats["expertise"]
	stats_text += "💡 창의성: %d\n" % GameData.stats["creativity"]
	stats_text += "⭐ 평판: %d\n\n" % GameData.stats["reputation"]
	
	stats_text += "=== 활동 통계 ===\n\n"
	stats_text += "📅 총 근무: %d일\n" % GameData.total_days_passed
	stats_text += "📊 완료한 업무: %d건\n" % GameData.total_work_done
	stats_text += "💻 야근: %d회\n" % GameData.total_overtime
	stats_text += "📚 교육 이수: %d회\n" % GameData.total_training
	stats_text += "🏖️ 휴식: %d회\n" % GameData.total_rest
	stats_text += "🍺 친목 활동: %d회\n\n" % GameData.total_social_events
	
	stats_text += "=== 관계도 ===\n\n"
	for person in GameData.relationships:
		var rel = GameData.relationships[person]
		var status = GameData.get_relationship_status(person)
		stats_text += "%s (%s): %s (%d)\n" % [rel["title"], rel["name"], status, rel["level"]]
	
	stats_text += "\n💰 최종 잔액: %s원" % format_number(GameData.money)
	
	final_stats.text = stats_text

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

func _on_restart_button_pressed():
	GameData.reset_game()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_quit_button_pressed():
	get_tree().quit()
