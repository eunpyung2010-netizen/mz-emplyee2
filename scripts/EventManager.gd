extends Node

# 이벤트 매니저 - 모든 게임 이벤트 관리

signal event_triggered(event_data)
signal event_completed(result)

var active_event = null

# === 이벤트 데이터베이스 ===
var event_database = {
	# === 업무 관련 이벤트 ===
	"urgent_task": {
		"title": "긴급 업무 요청",
		"description": "금요일 오후 5시, 퇴근 준비를 하던 중 박부장님이 다가옵니다.\n\n박부장: \"김신입씨, 미안한데 이 보고서 월요일 아침까지 필요해. 주말에 좀 처리해줄 수 있겠어?\"",
		"character": "boss",
		"choices": [
			{
				"text": "\"네, 알겠습니다!\" (주말 반납)",
				"effects": {
					"stats": {"work_skill": 5, "mental_health": -20, "stress": 15},
					"relationships": {"boss": 15, "colleague": -5},
					"money": 0,
					"other": {"overtime": 1}
				},
				"feedback": "박부장: \"역시 김신입을 믿어! 고생했어. 월요일에 보자.\"\n\n주말을 반납했지만, 부장님의 신뢰를 얻었습니다.\n하지만 약속을 취소해야 했고, 몸과 마음이 지칩니다..."
			},
			{
				"text": "\"죄송합니다만, 월요일 오후까지는 어떨까요?\" (협상 시도)",
				"effects": {
					"stats": {"social": 3, "stress": 5},
					"relationships": {"boss": -3},
					"success_rate": 0.5  # 대인관계 스탯에 따라 결정
				},
				"feedback_success": "박부장: \"음... 그래, 월요일 오후면 괜찮겠네. 그럼 부탁해.\"\n\n협상에 성공했습니다! 주말을 지켰고, 큰 불이익도 없었습니다.\n합리적인 의사소통의 중요성을 배웠습니다.",
				"feedback_fail": "박부장: \"...아니, 월요일 아침이 중요한 거야. 다시 생각해봐.\"\n\n협상에 실패했습니다. 어쩔 수 없이 주말에 일해야 할 것 같습니다...",
				"effects_fail": {
					"stats": {"work_skill": 5, "mental_health": -20, "stress": 15},
					"relationships": {"boss": 5},
					"other": {"overtime": 1}
				}
			},
			{
				"text": "\"죄송하지만 이미 약속이 있어서 어렵습니다\" (거절)",
				"effects": {
					"stats": {"mental_health": 10, "stress": -5, "reputation": -10},
					"relationships": {"boss": -20, "senior": -10},
					"other": {"refused": 1}
				},
				"feedback": "박부장: \"...그래? 알았어. 다른 사람한테 부탁해야겠네.\"\n\n부장님이 실망한 표정으로 돌아갑니다.\n개인 시간은 지켰지만, 조직 내 평판에 타격을 입었습니다.\n\n선배: \"신입이 거절하면 어떡해... 우리가 해야 하잖아.\""
			}
		]
	},
	
	"senior_work_dump": {
		"title": "선배의 업무 떠넘기기",
		"description": "화요일 오후, 이과장 선배가 다가옵니다.\n\n이과장: \"신입, 이거 좀 처리해줘. 나 지금 바빠서. 간단한 거니까 금방 할 거야.\"\n\n(하지만 보니까 3-4시간은 걸릴 업무입니다. 분명 선배 담당 업무인데...)",
		"character": "senior",
		"choices": [
			{
				"text": "\"네, 알겠습니다...\" (조용히 처리)",
				"effects": {
					"stats": {"work_skill": 3, "mental_health": -15, "stress": 10, "reputation": -5},
					"relationships": {"senior": 5},
					"other": {"overtime": 1}
				},
				"feedback": "이과장: \"그래, 착하네. 나중에 밥 한 번 살게!\"\n\n업무를 떠맡았습니다. 야근해야 할 것 같습니다.\n선배는 기분 좋게 퇴근했고, 당신은 홀로 남았습니다.\n\n💡 교훈: 무조건 착한 것만이 능사는 아닙니다. 경계를 지키는 법도 배워야 합니다."
			},
			{
				"text": "\"죄송하지만 제 업무도 밀려있어서...\" (공손히 거절)",
				"effects": {
					"stats": {"mental_health": 5, "stress": 5, "reputation": 3},
					"relationships": {"senior": -10},
					"success_rate": 0.4
				},
				"feedback_success": "이과장: \"...그래? 알았어. 그럼 어쩔 수 없지.\"\n\n선배가 시큰둥하게 돌아갑니다.\n관계는 약간 나빠졌지만, 자신의 업무에 집중할 수 있게 되었습니다.\n\n💡 교훈: 때로는 거절도 필요합니다. 자신의 업무 우선순위를 지키세요.",
				"feedback_fail": "이과장: \"아, 신입이 선배 부탁도 못 들어줘? 실망인데?\"\n\n분위기가 싸늘해집니다...\n어쩔 수 없이 업무를 떠맡게 되었습니다.",
				"effects_fail": {
					"stats": {"work_skill": 3, "mental_health": -20, "stress": 15},
					"relationships": {"senior": -5},
					"other": {"overtime": 1}
				}
			},
			{
				"text": "\"팀장님께 우선순위를 여쭤보겠습니다\" (상급자에게 보고)",
				"effects": {
					"stats": {"reputation": 5, "stress": 10},
					"relationships": {"senior": -15, "boss": 10}
				},
				"feedback": "박부장: \"신입이 맞네. 이과장, 자기 업무는 자기가 해야지.\"\n이과장: \"...네, 알겠습니다.\"\n\n선배는 당신을 노려봅니다. 관계가 나빠졌지만,\n부장님은 당신의 대처를 긍정적으로 평가했습니다.\n\n💡 교훈: 부당한 상황에서는 절차에 따라 대응하는 것도 방법입니다."
			}
		]
	},
	
	"friend_meeting": {
		"title": "친구의 갑작스러운 약속 제안",
		"description": "수요일 저녁, 친한 친구에게서 연락이 왔습니다.\n\n친구: \"야, 오늘 저녁 술 한잔하자! 너무 오랜만이잖아.\"\n\n(하지만 내일 중요한 프레젠테이션이 있고, 준비가 덜 됐습니다...)",
		"character": "friend",
		"choices": [
			{
				"text": "\"그래! 나가자!\" (친구 만나기)",
				"effects": {
					"stats": {"mental_health": 15, "stress": -10, "work_skill": -5},
					"money": -50000,
					"other": {"social_event": 1}
				},
				"feedback": "친구와 즐거운 시간을 보냈습니다!\n스트레스가 풀리고 기분이 좋아졌습니다.\n\n하지만 늦게 들어와서 프레젠테이션 준비를 못 했습니다.\n내일이 걱정되네요..."
			},
			{
				"text": "\"미안, 내일 중요한 일이 있어서...\" (거절)",
				"effects": {
					"stats": {"mental_health": -5, "stress": 5, "work_skill": 5},
					"relationships": {}
				},
				"feedback": "친구: \"그래... 알았어. 다음에 보자.\"\n\n프레젠테이션 준비에 집중할 수 있었습니다.\n하지만 친구와의 약속을 또 미뤘네요...\n\n💡 교훈: 일과 삶의 균형을 맞추는 것은 항상 어려운 선택입니다."
			},
			{
				"text": "\"1시간만 간단히 볼까?\" (절충안)",
				"effects": {
					"stats": {"mental_health": 8, "stress": -5, "work_skill": 0},
					"money": -30000,
					"other": {"social_event": 1}
				},
				"feedback": "친구: \"그래도 좋지! 짧게라도 보자.\"\n\n간단히 만나서 수다를 떨었습니다.\n기분 전환도 되고, 준비 시간도 확보했습니다!\n\n💡 교훈: 극단적인 선택보다 절충안을 찾는 지혜도 필요합니다."
			}
		]
	},
	
	"customer_complaint": {
		"title": "화난 민원인",
		"description": "목요일 오전, 한 민원인이 화가 나서 큰 소리를 지르고 있습니다.\n\n민원인: \"이게 뭐야! 처리가 왜 이렇게 느려! 책임자 나와!\"\n\n(선배들은 모두 자리를 피했고, 당신만 남았습니다...)",
		"character": "civilian",
		"choices": [
			{
				"text": "\"죄송합니다. 제가 확인해보겠습니다\" (정면 대응)",
				"effects": {
					"stats": {"social": 8, "stress": 15, "reputation": 10, "mental_health": -10},
					"relationships": {"boss": 10, "senior": -5}
				},
				"feedback": "민원인: \"...그래, 빨리 좀 처리해줘.\"\n\n차분하게 상황을 설명하고 해결책을 제시했습니다.\n민원인이 진정하고 돌아갔습니다.\n\n박부장: \"잘 대처했어. 신입답지 않은 침착함이었어.\"\n\n💡 교훈: 감정에 휩쓸리지 않고 차분히 대응하는 것이 중요합니다."
			},
			{
				"text": "\"잠시만 기다려주세요\" (상급자 호출)",
				"effects": {
					"stats": {"stress": 5, "reputation": -3},
					"relationships": {"boss": -5}
				},
				"feedback": "박부장: \"신입이 이런 것도 못 해? 내가 가야겠네.\"\n\n부장님이 민원을 처리했습니다.\n상황은 해결됐지만, 당신의 평가는 좋지 않습니다.\n\n💡 교훈: 모든 것을 상급자에게 미루면 성장할 수 없습니다."
			},
			{
				"text": "\"고객님, 진정하세요!\" (강하게 대응)",
				"effects": {
					"stats": {"stress": 10, "reputation": -15, "mental_health": -15},
					"relationships": {"boss": -15}
				},
				"feedback": "민원인: \"뭐야! 공무원이 이런 식으로 나와!\"\n\n상황이 더 악화되었습니다.\n부장님이 황급히 달려와 사태를 수습했습니다.\n\n박부장: \"신입, 민원 대응 교육 다시 받아야겠어.\"\n\n💡 교훈: 감정적으로 대응하면 상황만 악화됩니다."
			}
		]
	},
	
	"mistake_coverup": {
		"title": "실수 발견",
		"description": "금요일 오후, 당신은 중요한 문서에서 실수를 발견했습니다.\n하지만 이미 상급자에게 보고된 상태입니다.\n\n(지금 말하면 야단맞을 것 같지만... 그냥 넘어가면 더 큰 문제가 될 수도...)",
		"character": "self",
		"choices": [
			{
				"text": "\"부장님, 실수가 있습니다!\" (즉시 보고)",
				"effects": {
					"stats": {"reputation": 15, "stress": 10, "work_skill": 5},
					"relationships": {"boss": 10}
				},
				"feedback": "박부장: \"신입, 실수는 누구나 하는 거야. 중요한 건 빨리 말한 거지.\"\n\n즉시 수정되었고, 큰 문제를 막았습니다.\n솔직함이 오히려 신뢰를 얻었습니다.\n\n💡 교훈: 실수를 숨기는 것보다 빨리 인정하고 해결하는 것이 낫습니다."
			},
			{
				"text": "\"조용히 수정하자...\" (몰래 수정)",
				"effects": {
					"stats": {"stress": 20, "mental_health": -10},
					"success_rate": 0.3
				},
				"feedback_success": "다행히 아무도 눈치채지 못했습니다.\n하지만 가슴이 두근거립니다...\n\n💡 교훈: 이번엔 운이 좋았지만, 다음에도 그럴까요?",
				"feedback_fail": "박부장: \"이거 누가 수정한 거야? 김신입, 너였어?\"\n\n들켰습니다. 더 큰 문제가 되었습니다.\n솔직하지 못한 태도까지 지적받았습니다.\n\n💡 교훈: 작은 거짓말이 더 큰 문제를 만듭니다.",
				"effects_fail": {
					"stats": {"reputation": -20, "stress": 30, "mental_health": -20},
					"relationships": {"boss": -25}
				}
			}
		]
	},
	
	"team_dinner": {
		"title": "팀 회식 초대",
		"description": "수요일 저녁, 팀 회식이 있습니다.\n\n이과장: \"오늘 회식인데, 신입은 당연히 오는 거지?\"\n\n(하지만 오늘은 정말 쉬고 싶고, 개인 약속도 있습니다...)",
		"character": "senior",
		"choices": [
			{
				"text": "\"네, 가겠습니다!\" (참석)",
				"effects": {
					"stats": {"social": 10, "mental_health": -5, "stress": 5},
					"relationships": {"boss": 5, "senior": 10, "colleague": 10},
					"money": -40000,
					"other": {"social_event": 1}
				},
				"feedback": "팀원들과 즐거운 시간을 보냈습니다.\n회사 사람들과 가까워진 느낌입니다.\n\n박부장: \"역시 회식은 이렇게 다 같이 있을 때 좋지!\"\n\n하지만 집에 늦게 들어가고, 내일 피곤할 것 같네요..."
			},
			{
				"text": "\"죄송합니다, 개인 사정이 있어서...\" (불참)",
				"effects": {
					"stats": {"mental_health": 15, "stress": -10},
					"relationships": {"senior": -10, "colleague": -5}
				},
				"feedback": "이과장: \"아... 그래? 아쉽네. 다음엔 꼭 와.\"\n\n편하게 쉬었지만, 팀원들과의 관계는 약간 소원해진 느낌입니다.\n\n💡 교훈: 회식은 선택이지만, 관계 형성에는 영향을 줍니다."
			},
			{
				"text": "\"1차만 참석하겠습니다\" (절충)",
				"effects": {
					"stats": {"social": 7, "mental_health": 5, "stress": 0},
					"relationships": {"boss": 3, "senior": 5, "colleague": 5},
					"money": -25000,
					"other": {"social_event": 1}
				},
				"feedback": "박부장: \"요즘 젊은 친구들은 현명하네. 적당히 즐기고 가는구나.\"\n\n얼굴도 비추고, 일찍 귀가도 했습니다.\n적당한 선택이었던 것 같습니다!\n\n💡 교훈: 모 아니면 도가 아닌, 중간 지점을 찾는 것도 지혜입니다."
			}
		]
	}
}

# === 이벤트 트리거 ===
func trigger_random_event() -> Dictionary:
	var available_events = event_database.keys()
	var event_key = available_events[randi() % available_events.size()]
	return trigger_event(event_key)

func trigger_event(event_key: String) -> Dictionary:
	if event_key in event_database:
		active_event = event_database[event_key].duplicate(true)
		active_event["key"] = event_key
		emit_signal("event_triggered", active_event)
		return active_event
	return {}

# === 선택 처리 ===
func process_choice(event_key: String, choice_index: int) -> Dictionary:
	if not event_key in event_database:
		return {}
	
	var event = event_database[event_key]
	if choice_index >= event["choices"].size():
		return {}
	
	var choice = event["choices"][choice_index]
	var result = {
		"choice_text": choice["text"],
		"feedback": "",
		"effects": {}
	}
	
	# 성공률 체크 (있는 경우)
	if "success_rate" in choice:
		var success = check_success(choice["success_rate"])
		if success:
			result["feedback"] = choice.get("feedback_success", choice.get("feedback", ""))
			result["effects"] = choice.get("effects", {})
		else:
			result["feedback"] = choice.get("feedback_fail", choice.get("feedback", ""))
			result["effects"] = choice.get("effects_fail", choice.get("effects", {}))
	else:
		result["feedback"] = choice.get("feedback", "")
		result["effects"] = choice.get("effects", {})
	
	# 효과 적용
	apply_effects(result["effects"])
	
	# 이벤트 기록
	GameData.event_responses.append({
		"event": event_key,
		"choice": choice_index,
		"day": GameData.total_days_passed
	})
	
	emit_signal("event_completed", result)
	active_event = null
	
	return result

func check_success(base_rate: float) -> bool:
	# 능력치에 따라 성공률 조정
	var social_bonus = GameData.stats["social"] / 200.0  # 최대 +0.5
	var reputation_bonus = GameData.stats["reputation"] / 400.0  # 최대 +0.25
	
	var final_rate = base_rate + social_bonus + reputation_bonus
	final_rate = clamp(final_rate, 0.0, 0.95)  # 최대 95%
	
	return randf() < final_rate

func apply_effects(effects: Dictionary):
	# 스탯 변화
	if "stats" in effects:
		for stat in effects["stats"]:
			GameData.change_stat(stat, effects["stats"][stat])
	
	# 관계도 변화
	if "relationships" in effects:
		for person in effects["relationships"]:
			GameData.change_relationship(person, effects["relationships"][person])
	
	# 돈 변화
	if "money" in effects:
		var amount = effects["money"]
		if amount > 0:
			GameData.earn_money(amount)
		else:
			GameData.spend_money(-amount)
	
	# 기타 효과
	if "other" in effects:
		for key in effects["other"]:
			match key:
				"overtime":
					GameData.total_overtime += effects["other"][key]
				"social_event":
					GameData.total_social_events += effects["other"][key]
				"refused":
					GameData.refused_count += effects["other"][key]

# === 컨텍스트 기반 이벤트 선택 ===
func get_contextual_event() -> String:
	var game_data = GameData
	
	# 스트레스가 높으면
	if game_data.stats["stress"] > 70:
		return "friend_meeting"  # 휴식 관련 이벤트
	
	# 관계가 나쁘면
	if game_data.get_relationship_level("senior") < 40:
		return "senior_work_dump"
	
	# 금요일 오후면
	if game_data.current_day == 5 and game_data.current_time_slot == "afternoon":
		if randf() > 0.5:
			return "urgent_task"
	
	# 기본: 랜덤
	var keys = event_database.keys()
	return keys[randi() % keys.size()]
