extends Control

@onready var status_label = $AnimationContainer/Panel/VBoxContainer/StatusLabel
@onready var rank_label = $AnimationContainer/Panel/VBoxContainer/RankLabel
@onready var rank_description = $AnimationContainer/Panel/VBoxContainer/RankDescription
@onready var result_details = $AnimationContainer/Panel/VBoxContainer/ResultDetails
@onready var continue_button = $AnimationContainer/Panel/VBoxContainer/ContinueButton
@onready var timer = $Timer

var result = null

func _ready():
	# 마지막 경연대회 결과 가져오기
	if GameData.competition_history.size() > 0:
		result = GameData.competition_history[-1]
	
	# 애니메이션 시작
	timer.start()

func _on_timer_timeout():
	if not result:
		return
	
	# 등수 표시
	status_label.text = "심사 완료!"
	
	var rank = result["rank"]
	var total = result["total_participants"]
	
	# 등수에 따른 이모티콘과 색상
	var rank_emoji = ""
	var rank_color = Color.WHITE
	
	if rank == 1:
		rank_emoji = "🥇"
		rank_color = Color(1, 0.84, 0)  # 금색
	elif rank == 2:
		rank_emoji = "🥈"
		rank_color = Color(0.75, 0.75, 0.75)  # 은색
	elif rank == 3:
		rank_emoji = "🥉"
		rank_color = Color(0.8, 0.5, 0.2)  # 동색
	elif rank <= 5:
		rank_emoji = "🎖️"
		rank_color = Color(0.6, 0.8, 1)
	else:
		rank_emoji = "📋"
		rank_color = Color(0.7, 0.7, 0.7)
	
	rank_label.text = "%s %d등" % [rank_emoji, rank]
	rank_label.modulate = rank_color
	
	rank_description.text = "(%d명 중 %d위)" % [total, rank]
	
	# 상세 결과
	var details_text = ""
	details_text += "[center][b]%s[/b][/center]\n\n" % result["competition"]
	details_text += "내 점수: %.1f점\n" % result["score"]
	details_text += "참가자 수: %d명\n\n" % total
	
	# 상금 및 보상
	if result["prize"]:
		var prize = result["prize"]
		details_text += "[color=yellow][b]🎁 수상 내역[/b][/color]\n\n"
		details_text += "%s\n\n" % prize["title"]
		
		# 의상 정보
		var outfit_id = prize["outfit"]
		if outfit_id in GameData.outfit_data:
			var outfit = GameData.outfit_data[outfit_id]
			details_text += "[b]👔 %s[/b]\n" % outfit["name"]
			details_text += "%s\n" % outfit["description"]
			if outfit["bonus"]:
				details_text += "보너스: "
				for stat in outfit["bonus"]:
					details_text += "%s +%d " % [stat, outfit["bonus"][stat]]
				details_text += "\n"
		
		details_text += "\n💰 상금: %s원\n" % format_number(prize["money"])
		details_text += "⭐ 평판: +%d\n" % prize["reputation"]
		details_text += "🤝 신뢰도: +%d\n" % prize["trust"]
	else:
		details_text += "[color=gray]아쉽게도 입상하지 못했습니다.[/color]\n\n"
		details_text += "다음 기회에 더 좋은 결과를 기대해봅시다!"
	
	result_details.text = details_text
	
	# 확인 버튼 표시
	continue_button.show()

func _on_continue_pressed():
	# 의상 착용 옵션 제공 (입상 시)
	if result and result["prize"]:
		var outfit_id = result["prize"]["outfit"]
		# 자동으로 새 의상 착용
		GameData.equip_outfit(outfit_id)
	
	# 메인 화면으로
	get_tree().change_scene_to_file("res://scenes/GameMain.tscn")

func format_number(num: int) -> String:
	var str_num = str(num)
	var result_str = ""
	var count = 0
	for i in range(str_num.length() - 1, -1, -1):
		if count == 3:
			result_str = "," + result_str
			count = 0
		result_str = str_num[i] + result_str
		count += 1
	return result_str
