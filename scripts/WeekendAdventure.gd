extends Control

# 주말 모험 모드
signal adventure_completed(results)

@onready var location_selection = $Panel/LocationSelection
@onready var adventure_scene = $Panel/AdventureScene
@onready var location_buttons = $Panel/LocationSelection/VBoxContainer/LocationButtons
@onready var scene_title = $Panel/AdventureScene/VBoxContainer/SceneTitle
@onready var scene_description = $Panel/AdventureScene/VBoxContainer/SceneDescription
@onready var choice_container = $Panel/AdventureScene/VBoxContainer/ChoiceContainer
@onready var result_text = $Panel/AdventureScene/VBoxContainer/ResultText
@onready var continue_button = $Panel/AdventureScene/VBoxContainer/ContinueButton

var selected_location = ""
var current_stage = 0
var accumulated_effects = {"stats": {}, "money": 0, "items": [], "context_history": []}
var adventure_completed_flag = false

func _ready():
	show_location_selection()
	continue_button.pressed.connect(_on_continue_pressed)
	result_text.visible = false

func show_location_selection():
	location_selection.visible = true
	adventure_scene.visible = false
	
	for child in location_buttons.get_children():
		child.queue_free()
	
	# 4개 장소 버튼
	add_location_button("nature", "🏞️ 자연 힐링\n산과 바다로 떠나는 휴식")
	add_location_button("culture", "🎨 문화생활\n미술관, 영화, 공연 관람")
	add_location_button("selfdevelop", "📚 자기계발\n스터디, 강의, 독서로 성장")
	add_location_button("social", "🎮 사교활동\n친구, 모임, 네트워킹")

func add_location_button(key: String, label: String):
	var btn = Button.new()
	btn.text = label
	btn.custom_minimum_size = Vector2(400, 80)
	btn.add_theme_font_size_override("font_size", 20)
	btn.pressed.connect(_on_location_selected.bind(key))
	location_buttons.add_child(btn)

func _on_location_selected(location_key: String):
	selected_location = location_key
	current_stage = 0
	accumulated_effects = {"stats": {}, "money": 0, "items": [], "context_history": []}
	
	location_selection.visible = false
	adventure_scene.visible = true
	
	show_stage_1()

func show_stage_1():
	current_stage = 1
	result_text.visible = false
	continue_button.visible = false
	
	for child in choice_container.get_children():
		child.queue_free()
	
	match selected_location:
		"nature":
			scene_title.text = "🏞️ 자연 힐링 - 출발"
			scene_description.text = "토요일 아침, 집에서 나섭니다.\n오늘은 자연으로 힐링하러 가는 날!\n\n어디로 가시겠어요?"
			add_choice("🏔️ 북한산 등산 (무료, 힘들지만 보람)", {"stress": -10, "mental_health": 10, "work_skill": 3}, -10000, "mountain")
			add_choice("🌊 바다 드라이브 (교통비 50,000원)", {"stress": -8, "mental_health": 8, "creativity": 5}, -50000, "sea")
		"culture":
			scene_title.text = "🎨 문화생활 - 선택"
			scene_description.text = "토요일 오후, 문화생활을 즐기러 나왔습니다!\n\n무엇을 볼까요?"
			add_choice("🎬 영화 관람 (15,000원)", {"stress": -12, "creativity": 8}, -15000, "movie")
			add_choice("🖼️ 미술관 (20,000원)", {"creativity": 12, "mental_health": 8}, -20000, "museum")
		"selfdevelop":
			scene_title.text = "📚 자기계발 - 학습 시작"
			scene_description.text = "주말을 자기계발에 투자하기로 했습니다!\n\n어떤 방식으로 공부할까요?"
			add_choice("📖 서점에서 책 구매 (30,000원)", {"expertise": 5}, -30000, "book", ["📕 전문 서적"])
			add_choice("💻 온라인 강의 수강 (100,000원)", {"expertise": 8, "work_skill": 5}, -100000, "online")
		"social":
			scene_title.text = "🎮 사교활동 - 모임 선택"
			scene_description.text = "주말에 사람들을 만나기로 했습니다!\n\n누구를 만날까요?"
			add_choice("👫 친구들과 보드게임 카페", {"interpersonal": 10, "stress": -10}, -30000, "friends")
			add_choice("👔 업계 네트워킹 모임", {"reputation": 10, "interpersonal": 8, "expertise": 3}, -50000, "network")

func show_stage_2():
	current_stage = 2
	result_text.visible = false
	continue_button.visible = false
	
	for child in choice_container.get_children():
		child.queue_free()
	
	var context = get_last_context()
	
	match selected_location:
		"nature":
			if context == "mountain":
				scene_title.text = "🏞️ 자연 힐링 - 산 정상"
				scene_description.text = "산 정상 근처에 도착했습니다.\n땀은 흘렀지만 기분이 좋습니다."
				add_choice("📸 풍경 사진 찍기", {"creativity": 8, "mental_health": 5}, 0, "photo")
				add_choice("🧘 명상하기", {"mental_health": 15, "stress": -15}, 0, "meditation")
			else:  # sea
				scene_title.text = "🏞️ 자연 힐링 - 바닷가"
				scene_description.text = "바닷가에 도착했습니다.\n파도 소리가 마음을 편안하게 합니다."
				add_choice("🏊 바다 수영", {"mental_health": 12, "stress": -12}, 0, "swim")
				add_choice("🍽️ 해산물 먹기", {"mental_health": 10, "stress": -8}, -80000, "food")
		"culture":
			if context == "movie":
				scene_title.text = "🎨 문화생활 - 영화 감상"
				scene_description.text = "영화가 끝났습니다.\n생각할 거리가 많은 영화였네요."
				add_choice("☕ 카페에서 여운 즐기기 (8,000원)", {"creativity": 5, "mental_health": 5}, -8000, "cafe")
				add_choice("📝 영화 리뷰 작성", {"creativity": 10, "expertise": 3}, 0, "review")
			else:  # museum
				scene_title.text = "🎨 문화생활 - 미술관 감상"
				scene_description.text = "전시를 다 봤습니다.\n인상적인 작품이 많았어요."
				add_choice("🎨 굿즈 구매 (30,000원)", {"mental_health": 8, "creativity": 5}, -30000, "goods", ["🖼️ 명화 엽서"])
				add_choice("📸 작품 사진 찍기", {"creativity": 8}, 0, "photo")
		"selfdevelop":
			if context == "book":
				scene_title.text = "📚 자기계발 - 독서 중"
				scene_description.text = "책을 읽고 있습니다.\n내용이 흥미롭네요!"
				add_choice("📝 노트 정리하며 읽기", {"expertise": 10, "work_skill": 3}, 0, "notes")
				add_choice("🏃 빠르게 완독하기", {"expertise": 6}, 0, "fast")
			else:  # online
				scene_title.text = "📚 자기계발 - 강의 수강"
				scene_description.text = "강의를 듣고 있습니다.\n새로운 지식이 쌓입니다!"
				add_choice("💪 실습하며 따라하기", {"expertise": 12, "work_skill": 8}, 0, "practice")
				add_choice("📹 녹화하며 복습 준비", {"expertise": 10}, 0, "record")
		"social":
			if context == "friends":
				scene_title.text = "🎮 사교활동 - 친구들과"
				scene_description.text = "친구들과 즐거운 시간을 보내고 있습니다.\n오랜만이라 더 반가워요!"
				add_choice("🍻 2차 가기 (40,000원)", {"interpersonal": 8, "stress": -15, "mental_health": 10}, -40000, "drink")
				add_choice("☕ 카페에서 수다", {"interpersonal": 5, "mental_health": 8}, -15000, "cafe")
			else:  # network
				scene_title.text = "🎮 사교활동 - 네트워킹"
				scene_description.text = "명함을 주고받으며 대화합니다.\n유익한 정보가 많네요!"
				add_choice("💼 적극적으로 교류하기", {"reputation": 15, "interpersonal": 10, "work_skill": 5}, 0, "active")
				add_choice("👂 경청하며 배우기", {"expertise": 8, "interpersonal": 5}, 0, "listen")

func show_stage_3():
	current_stage = 3
	result_text.visible = false
	continue_button.visible = false
	
	for child in choice_container.get_children():
		child.queue_free()
	
	match selected_location:
		"nature":
			scene_title.text = "🏞️ 자연 힐링 - 귀가"
			scene_description.text = "해가 지고 있습니다.\n정말 좋은 하루였어요!"
			add_final_choice("🚶 천천히 걸어가며 여운 즐기기", {"mental_health": 8, "stress": -5}, 0, "완벽한 힐링 주말이었습니다!\n내일 출근이 두렵지 않네요.")
			add_final_choice("📱 SNS에 사진 업로드", {"mental_health": 5, "reputation": 5, "interpersonal": 3}, 0, "친구들이 좋아요를 많이 눌렀어요!\n평판이 올랐습니다.")
		"culture":
			scene_title.text = "🎨 문화생활 - 저녁"
			scene_description.text = "벌써 저녁이네요.\n문화생활 후 저녁은?"
			add_final_choice("🍝 레스토랑에서 저녁 (40,000원)", {"mental_health": 10, "stress": -8}, -40000, "완벽한 문화생활 데이였습니다!\n창의성과 감수성이 충만합니다.")
			add_final_choice("🏠 집에서 간단히", {"mental_health": 3}, 0, "알차게 문화생활을 즐겼습니다.\n비용도 아끼고 좋았어요!")
		"selfdevelop":
			scene_title.text = "📚 자기계발 - 마무리"
			scene_description.text = "많은 것을 배웠습니다!\n이제 어떻게 활용할까요?"
			add_final_choice("💼 업무에 바로 적용 계획", {"work_skill": 8, "reputation": 5}, 0, "실전에 써먹을 수 있는 주말이었습니다!\n월요일이 기대되네요.")
			add_final_choice("👥 스터디 모임 찾기", {"expertise": 5, "interpersonal": 8}, 0, "같이 공부할 사람들을 찾았습니다.\n네트워킹도 되고 좋네요!")
		"social":
			scene_title.text = "🎮 사교활동 - 마무리"
			scene_description.text = "즐거운 시간이었습니다.\n헤어지기 전에..."
			add_final_choice("📱 다음 약속 잡기", {"interpersonal": 10, "reputation": 8}, 0, "관계가 더욱 돈독해졌습니다!\n인맥이 넓어진 느낌이에요.")
			add_final_choice("🎁 작은 선물 주고받기", {"interpersonal": 12, "reputation": 5}, -20000, "마음을 전하는 선물을 주고받았습니다.\n정말 따뜻한 주말이었어요!", ["🎁 우정의 선물"])

func add_choice(text: String, stats: Dictionary, money: int, context: String, items: Array = []):
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(600, 60)
	btn.add_theme_font_size_override("font_size", 18)
	btn.pressed.connect(_on_choice_made.bind(stats, money, items, context, false))
	choice_container.add_child(btn)

func add_final_choice(text: String, stats: Dictionary, money: int, final_text: String, items: Array = []):
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(600, 60)
	btn.add_theme_font_size_override("font_size", 18)
	btn.pressed.connect(_on_choice_made.bind(stats, money, items, final_text, true))
	choice_container.add_child(btn)

func _on_choice_made(stats: Dictionary, money: int, items: Array, context_or_text: String, is_final: bool):
	# 효과 적용
	for stat in stats:
		if not accumulated_effects.stats.has(stat):
			accumulated_effects.stats[stat] = 0
		accumulated_effects.stats[stat] += stats[stat]
	accumulated_effects.money += money
	for item in items:
		accumulated_effects.items.append(item)
	
	# 선택지 숨기기
	for child in choice_container.get_children():
		child.queue_free()
	
	if is_final:
		show_final_result(context_or_text)
	else:
		accumulated_effects.context_history.append(context_or_text)
		result_text.visible = true
		result_text.text = "진행 중..."
		continue_button.visible = true
		continue_button.text = "다음 →"

func show_final_result(final_message: String):
	adventure_completed_flag = true
	result_text.visible = true
	
	var location_name = ""
	match selected_location:
		"nature": location_name = "🏞️ 자연 힐링"
		"culture": location_name = "🎨 문화생활"
		"selfdevelop": location_name = "📚 자기계발"
		"social": location_name = "🎮 사교활동"
	
	var result = "\n━━━━━━━━━━━━━━━━\n"
	result += "🎊 %s 완료!\n\n" % location_name
	result += "%s\n\n" % final_message
	result += "━━━━━━━━━━━━━━━━\n\n"
	result += "📊 총 변화:\n\n"
	
	var stat_names = {
		"work_skill": "📊 업무능력",
		"interpersonal": "💑 대인관계",
		"mental_health": "😊 정신건강",
		"expertise": "🎓 전문성",
		"creativity": "💡 창의성",
		"stress": "😰 스트레스",
		"reputation": "⭐ 평판"
	}
	
	for stat in accumulated_effects.stats:
		var change = accumulated_effects.stats[stat]
		var sign = "+" if change > 0 else ""
		result += "%s: %s%d\n" % [stat_names.get(stat, stat), sign, change]
	
	if accumulated_effects.money != 0:
		var sign = "+" if accumulated_effects.money > 0 else ""
		result += "\n💰 돈: %s%d원\n" % [sign, accumulated_effects.money]
	
	if accumulated_effects.items.size() > 0:
		result += "\n🎁 획득 아이템:\n"
		for item in accumulated_effects.items:
			result += "  • %s\n" % item
	
	result_text.text = result
	continue_button.visible = true
	continue_button.text = "집으로 돌아가기 🏠"

func _on_continue_pressed():
	if adventure_completed_flag:
		apply_to_game_data()
		get_tree().change_scene_to_file("res://scenes/WeeklySchedule.tscn")
	else:
		if current_stage == 1:
			show_stage_2()
		elif current_stage == 2:
			show_stage_3()

func get_last_context() -> String:
	if accumulated_effects.context_history.size() > 0:
		return accumulated_effects.context_history[-1]
	return ""

func apply_to_game_data():
	var game_data = get_node("/root/GameData")
	
	# 능력치 적용
	for stat in accumulated_effects.stats:
		var change = accumulated_effects.stats[stat]
		if game_data.stats.has(stat):
			game_data.stats[stat] = clamp(game_data.stats[stat] + change, 0, 100)
	
	# 돈 적용
	game_data.money = max(0, game_data.money + accumulated_effects.money)
	
	# 아이템 적용
	for item in accumulated_effects.items:
		if not game_data.inventory.has(item):
			game_data.inventory[item] = 0
		game_data.inventory[item] += 1
