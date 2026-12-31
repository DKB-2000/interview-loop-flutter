# interview_loop (Flutter Android 앱)

실제로 본 면접을 기록하고, 여러 회사에서 반복된 질문과 약점을 모아 다음 면접 준비로 잇는 앱의 Android 클라이언트다.

- 백엔드(Spring Boot): https://github.com/DKB-2000/interview-loop-app
- 디자인 시안·명세: 백엔드 저장소의 `docs/design/`
- **개발 환경 설정(새 PC):** 백엔드 저장소의 [`docs/setup.md`](https://github.com/DKB-2000/interview-loop-app/blob/main/docs/setup.md)

## 빠른 시작

```powershell
flutter pub get
flutter test
flutter run            # 에뮬레이터를 먼저 켜고, 백엔드(localhost:8080)도 실행해 둔다
```

에뮬레이터에서는 `http://10.0.2.2:8080`으로 PC의 백엔드에 접속한다.

## 빌드 옵션 (`--dart-define`)

| 이름 | 기본값 | 설명 |
|---|---|---|
| `API_BASE_URL` | `http://10.0.2.2:8080` | 백엔드 주소 |
| `REQUIRE_LOGIN` | `false` | 로그인 필수, 설정의 계정 항목 표시. 백엔드 인증 API가 생기면 켜고, **출시 전에 기본값을 `true`로 바꾼다** |
| `WEAKNESS_NOTE` | `false` | 약점 노트 탭. 꺼져 있으면 준비 중 화면을 보여 주고 관련 API를 호출하지 않는다. 백엔드에 `GET /weakness-notes`와 `PUT /questions/{id}/prepared`가 생기면 켠다 |
| `PRIVACY_POLICY_URL` | 없음 | 개인정보처리방침 주소. 없으면 링크를 숨긴다. 출시 빌드에는 꼭 필요하다 |

## 구조

공식 Flutter 아키텍처(MVVM)를 따른다.

- `lib/config/`: 앱 설정(API 주소 등)
- `lib/data/`: API 클라이언트, Repository
- `lib/domain/`: 모델
- `lib/ui/`: 화면별 View·ViewModel, 공통 위젯과 테마
- `lib/l10n/`: 한국어 문구(ARB)
- `lib/utils/`: 공통 유틸리티
