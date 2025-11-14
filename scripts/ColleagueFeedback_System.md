# 🤝 동료 피드백 시스템 (Phase 3)

## 개요
월간 평가 시 동료들의 피드백을 받는 시스템입니다.
능력치와 선택에 따라 다양한 피드백이 생성됩니다.

## 피드백 생성 로직

### 1. 피드백 제공 인물

#### 필수 피드백
- **박과장** (직속 상사): 항상 피드백 제공
  - 성과 기반 평가
  - 업무 능력 조언

#### 조건부 피드백
- **최대리** (선배): 평판 70 이상일 때
  - 전문성 피드백
  - 멘토링 관련
  
- **이사원** (동기): 대인관계 60 이상일 때
  - 팀워크 피드백
  - 긍정적 지지
  
- **김팀장** (팀장): 스트레스 75 이상 OR 성과 50 미만일 때
  - 걱정/우려 피드백
  - 지원 제안

### 2. 피드백 유형

#### 긍정적 피드백 (성과 우수 시)
```
"이번 달 정말 수고했어요. 다음 분기 프로젝트 리더를 맡아보는 건 어때요?"
"같이 일하기 정말 좋아요! 항상 도움 받고 있습니다."
"전문성이 많이 늘었네요. 후배들한테 좋은 멘토가 되어줘요."
```

#### 개선 제안 (성과 보통 시)
```
"업무 스킬을 좀 더 키워보면 좋겠어요. 교육 프로그램 신청해볼까요?"
"잘하고 있어요. 이 페이스로 계속 가면 됩니다."
"점점 더 성장하는 게 보여요. 계속 노력하면 좋은 결과 있을 거예요."
```

#### 우려 표명 (건강/스트레스 높을 때)
```
"너무 무리하지 마세요. 건강이 우선입니다."
"요즘 많이 힘들어 보이는데 괜찮으세요?"
"업무에 집중하기 어려운 상황인가요? 도움이 필요하면 언제든 말해요."
```

## 구현 방법

### MonthlyReview.gd에 이미 구현됨

```gdscript
func generate_colleague_feedback(game_data, data):
	var feedbacks = []
	
	# 상사 피드백 (항상)
	var manager_fb = {
		"name": "박과장",
		"title": "직속 상사",
		"comment": get_manager_detailed_comment(data, stats)
	}
	feedbacks.append(manager_fb)
	
	# 동료 피드백 (조건부)
	if stats.interpersonal >= 60:
		var colleague_fb = {
			"name": "이사원",
			"title": "동기",
			"comment": get_colleague_comment(data, stats, "positive")
		}
		feedbacks.append(colleague_fb)
	
	# 선배 피드백 (조건부)
	if stats.reputation >= 70:
		var senior_fb = {
			"name": "최대리",
			"title": "선배",
			"comment": get_senior_comment(data, stats)
		}
		feedbacks.append(senior_fb)
	
	# 우려 피드백 (조건부)
	if data.avg_stress > 75 or data.avg_completion < 50:
		var concern_fb = {
			"name": "김팀장",
			"title": "팀장",
			"comment": get_concern_comment(data, stats)
		}
		feedbacks.append(concern_fb)
	
	return feedbacks
```

## 피드백 영향

### 게임플레이 효과
1. **플레이어 정보 제공**
   - 현재 상태 인식
   - 개선 방향 제시
   
2. **몰입도 증가**
   - 캐릭터 간 관계 표현
   - 사실적인 직장 문화 반영
   
3. **전략적 힌트**
   - 능력치 관리 가이드
   - 선택의 결과 피드백

### 확장 가능성
- 더 많은 동료 추가
- 피드백 다양화
- 관계도 시스템과 연동
- 특별 이벤트 트리거

## 활용 팁

### 플레이어를 위한 가이드
```
💡 피드백을 잘 활용하세요!

긍정적 피드백이 많다면:
→ 현재 전략 유지
→ 더 도전적인 목표 설정

개선 제안이 많다면:
→ 능력치 균형 점검
→ 활동 우선순위 조정

우려 피드백이 나온다면:
→ 스트레스 관리 필요
→ 워라밸 개선 시급
```

---

## 향후 개선 계획

### Phase 4 (추후)
- [ ] 더 세밀한 피드백 분류
- [ ] 동료별 성격 설정
- [ ] 누적 피드백 히스토리
- [ ] 피드백 기반 특별 이벤트
- [ ] 동료 관계 그래프 시각화

---

**현재 상태**: ✅ 기본 시스템 완성
**위치**: `MonthlyReview.gd` 내 구현 완료
