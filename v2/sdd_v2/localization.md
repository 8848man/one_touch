---
title: 앱 이름·다국어 배포 가이드
status: v2-prototype
version: 1.0
---

# 앱 이름 "폴더쏙"과 해외 배포 로컬라이징

2026-11-11 앱 이름을 "원터치"에서 **"폴더쏙"**으로 바꿨다. 지금은 모든 언어에서 "폴더쏙"으로 보이고, 해외 이름이 정해지면 아래 자리만 채우면 된다.

## 1. 이름이 보이는 곳 (전부 따로 관리)

| 어디 | 무엇을 바꾸나 | 언어별로 다르게 |
|---|---|---|
| 홈 화면 아이콘 아래 (Android) | `app/android/app/src/main/res/values/strings.xml`의 `app_name` | `res/values-en/`, `values-ja/`, `values-zh-rCN/` 등에 `strings.xml`을 추가 |
| 최근 앱 화면·앱 안 | `app/lib/l10n/app_<언어>.arb`의 `appName` | ARB마다 다른 값 |
| Play 스토어 제목 | Play Console › 기본 스토어 등록정보 (언어별 번역 추가) | 언어마다 입력. **최대 30자** |
| 이용약관 본문 | `app/assets/docs/terms_ko.md` | 현재 한국어만 |
| iOS 홈 화면 (나중에 출시할 때) | `ios/Runner/Info.plist`의 `CFBundleDisplayName` | `InfoPlist.strings` 언어별 파일 |
| 웹 | `app/web/manifest.json`, `index.html` | 언어별 지정 불가 (하나만) |

홈 화면 이름과 앱 안 이름(`app_name` ↔ `appName`)은 같은 값으로 맞춘다.

## 2. 언어 폴더 이름 규칙 (Android)

| 대상 | 폴더 | 메모 |
|---|---|---|
| 기본값 (아래에 없는 모든 언어) | `values` | **해외 이름을 정하면 여기를 영어 이름으로 바꾸고, 한국어는 `values-ko`로 옮기는 것을 권장.** 지금은 `values`가 "폴더쏙"이라 프랑스어 휴대폰에서도 한글 이름이 보인다 |
| 한국어 | `values-ko` | |
| 영어 | `values-en` | 국가별로 나누려면 `values-en-rGB` 등 |
| 일본어 | `values-ja` | |
| 중국어 간체 | `values-zh-rCN` (또는 `values-b+zh+Hans`) | `values-zh`만 두면 대만·홍콩(번체) 휴대폰에도 간체 이름이 뜬다 |
| 중국어 번체 (나중에) | `values-zh-rTW`, `values-zh-rHK` (또는 `values-b+zh+Hant`) | |

앱 안 문구의 중국어는 지금 `zh` 하나라 번체 지역에도 간체로 보인다 (scope R5 참고).

## 3. 이름을 정할 때 확인할 것

- **길이:** 홈 화면 이름은 휴대폰에 따라 영문 약 10~12자, 한글·한자·가나 5~6자를 넘으면 `…`로 잘린다. Play 스토어 제목은 30자까지 (부제 같은 설명을 붙일 수 있지만 키워드 나열은 정책 위반).
- **상표:** 나라마다 같은 이름의 상표·앱이 있는지 확인. 한국 KIPRIS, 국제 WIPO Global Brand Database, 미국 USPTO, 일본 J-PlatPat, 중국 CNIPA. Play 스토어에서 이름 검색도 함께.
- **뜻과 발음:** 해외 이름이 그 언어에서 이상한 뜻이나 비슷한 비속어가 없는지 원어민에게 확인. 로마자 표기(예: Foldersok/Folderssok)를 쓸지, 뜻을 옮긴 이름(예: 영어 "Snap Folder" 같은 형태)을 쓸지 먼저 정한다.
- **검색:** 스토어 검색은 제목과 설명의 단어로 찾으므로, 해외에서는 "camera", "album", "folder" 같은 단어가 제목이나 짧은 설명에 들어가면 유리하다.

## 4. 바꾸면 안 되거나 출시 전에 정해야 할 것

- **applicationId** `com.folderssok.app` (2026-11-11 확정, 이전 `com.onetouch.app.one_touch_camera_v2`): 앱의 고유 ID. **Play에 한 번 올리면 영원히 못 바꾼다.** 언어별 이름(라벨)과는 상관없고, 이름은 언제든 바꿀 수 있다. 영문 표기는 `folderssok` (Dart 패키지명·APK 파일명도 같음).
- **문의 메일** `onetouch.cam.help@gmail.com`: 이름과 다르다. 바꾸면 이용약관·문의하기 화면·`settings_screen.dart`의 `kSupportEmail`을 함께 고친다.
- **아이콘:** 아이콘은 언어별로 바꾸지 않는다 (모든 언어 같은 아이콘).

## 5. Play 스토어 등록정보 (언어별로 준비)

| 항목 | 제한 |
|---|---|
| 앱 이름 | 30자 |
| 간단한 설명 | 80자 |
| 자세한 설명 | 4,000자 |
| 스크린샷 | 언어별로 다르게 올릴 수 있음. 앱 화면 언어와 맞추는 것이 좋음 |
| 그래픽 이미지 | 1024×500 |

번역을 안 올린 언어는 기본 언어(한국어) 등록정보가 그대로 보인다.

## 6. 해외 이름이 정해지면 할 일 (순서)

1. `res/values/strings.xml`을 기본(영어) 이름으로, `res/values-ko/strings.xml`에 "폴더쏙", 필요한 언어 폴더 추가
2. `app_en/ja/zh.arb`의 `appName` 변경
3. Play Console 언어별 등록정보 입력
4. 이용약관에 해외용 버전이 필요한지 결정 (현재 한국어만, 해외 판매 시 영문 약관 권장)
