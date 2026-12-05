# AGENTS.md — v2 작업 규칙

`v2/` 폴더에서 일하는 AI 에이전트(Codex, Claude 등)가 지켜야 할 규칙. 제품·화면 명세는 [`sdd_v2/`](sdd_v2/README.md), 디자인은 [`design_system/`](design_system/README.md)을 따른다.

## 빌드 규칙

### Flutter 버전

- **Flutter 3.38 이상**으로 빌드한다 (2026-11-18). 결제 패키지 `in_app_purchase_android` 0.5+(Play 결제 라이브러리 8, Play Console 필수)가 3.38을 요구한다. 3.44+는 AGP 9·Gradle 9 이전 작업이 필요하므로 그 전까지 3.38.x를 쓴다.

### 버전

- 버전은 `app/pubspec.yaml`의 `version: <이름>+<번호>` 한 곳에서만 바꾼다 (예: `2.2.0+3`).
  - 이름(`2.2.0`): 기능 추가는 가운데 자리, 버그 수정은 끝자리를 올린다.
  - 번호(`+3`): 빌드를 배포할 때마다 1씩 올린다. 줄이지 않는다.
- `android/local.properties`의 `flutter.versionName/versionCode`는 Flutter CLI가 자동으로 덮어쓰므로 손으로 고치지 않는다. Android Studio의 Run만으로 빌드하면 이 값이 옛 버전으로 남을 수 있으니, 배포용 빌드는 반드시 아래 스크립트(CLI)로 만든다.

### 배포용 APK 만들기

```powershell
cd D:\projects\one_touch\v2
powershell -ExecutionPolicy Bypass -File tools\build_release.ps1
```

스크립트가 하는 일:

1. `pubspec.yaml`에서 버전 이름을 읽는다.
2. `flutter build apk --release`를 실행한다.
3. 결과를 `releases/folderssok-<버전 이름>-release.apk`로 복사한다 (예: `releases/folderssok-2.6.0-release.apk`). 2.6.0 이전 파일은 `one_touch_v2-…` 이름으로 남아 있다.

### Play 업로드용 AAB

```powershell
powershell -ExecutionPolicy Bypass -File tools\build_release.ps1 -Bundle
```

- 결과: `releases/folderssok-<버전 이름>-release.aab`. Play는 디버그 키로 서명한 번들을 받지 않으므로 업로드 키가 있어야 한다.
- 업로드 키: `.jks` 파일과 `app/android/key.properties`(비밀번호·경로). 둘 다 git에 올리지 않는다 (`.gitignore` 등록됨). `.jks`는 저장소 밖에 두고 따로 백업한다.
- `key.properties`가 있으면 릴리스 APK도 업로드 키로 서명된다. 그 전에 디버그 키로 설치한 테스트 앱은 한 번 지우고 다시 설치해야 한다.
- Play에 올릴 때마다 `pubspec.yaml`의 빌드 번호(`+N`)를 올린다. 같은 번호는 다시 올릴 수 없다.

### 산출물 이름

| 종류 | 이름 | 위치 |
|---|---|---|
| 릴리스 APK | `folderssok-<버전 이름>-release.apk` | `v2/releases/` |
| Play 업로드 AAB | `folderssok-<버전 이름>-release.aab` | `v2/releases/` |
| 디버그 APK | 공유하지 않는다 (느리고 용량이 2배) | `app/build/` (Flutter 기본 위치 그대로) |

- 같은 이름의 파일이 이미 있으면 스크립트가 멈춘다. 덮어쓰지 말고 `pubspec.yaml` 버전을 올린 뒤 다시 빌드한다.
- `app/build/app/outputs/flutter-apk/app-release.apk`는 중간 산출물이다. 공유는 `releases/`의 파일로 한다.

### 버전 관리 (git)

- `app/build/`, `releases/`, `*.apk`, `*.aab`는 커밋하지 않는다 (`.gitignore`에 등록됨).
- 배포한 APK는 git 대신 공유 드라이브나 GitHub Releases 같은 별도 저장소에 올린다.
- 버전을 올린 커밋에는 `pubspec.yaml` 변경만 포함하고, 메시지를 `chore: v2.2.0+3`처럼 쓴다.

## 문구와 다국어

- 화면에 보이는 문구는 코드에 직접 쓰지 않는다. `app/lib/l10n/app_ko.arb`(원문)에 키를 추가하고 `app_en.arb`, `app_ja.arb`, `app_zh.arb`에도 같은 키를 넣는다. 위젯에서는 `context.l10n.<키>`로 쓴다.
- `app_localizations*.dart`는 `flutter pub get` 때 자동 생성되는 파일이므로 손으로 고치지 않는다.
- 도메인·상태 코드(`core/`, `*_controller.dart`, `*_notifier.dart`)는 문구 대신 enum을 돌려주고, UI에서 문구로 바꾼다 (예: `AlbumNameError`, `CameraMessage`).
- `test/l10n_test.dart`가 4개 언어의 키가 모두 같은지 확인한다.

## 문서 (이용약관·데이터 안내)

- 원문은 `app/assets/docs/`. 이용약관은 `terms_ko.md`(한국어만), 데이터 안내는 `data_notice_<ko|en|ja|zh>.md`.
- 앱 동작(삭제·이름 변경·무료 제한·저장 위치)을 바꾸면 두 문서도 같이 고친다. 문서는 앱에 맞춘다 (2026-11-11 결정).
- 형식은 `# 제목`, `## 소제목`, 문단, `- ` 목록, `1. ` 번호 목록만 쓴다 (굵게 등 다른 Markdown은 그대로 글자로 보임).

## 큰 글꼴

- 새 화면은 `test/large_text_test.dart`에 추가해 휴대폰 최대 글꼴 × "아주 크게"(360×640, 4개 언어)에서 넘치지 않는지 확인한다.
- 고정 높이 영역의 글자는 `MediaQuery.withClampedTextScaling`으로 상한을 둔다 (카메라 1.3, 앨범 행 1.35).

## 테스트

배포용 빌드 전에 `app/`에서 `flutter analyze`와 `flutter test`를 통과시킨다.

### 하지 말 것

- `app/android/app/build.gradle.kts`에서 APK 파일 이름을 바꾸지 않는다. Flutter CLI가 `app-release.apk`라는 이름으로 결과를 찾기 때문에 빌드가 실패한다. 이름은 스크립트가 복사할 때 붙인다.
- 아이콘 후보 `design_system/app_icon/option_b_*`, `option_c_*`는 지우지 않는다 (나중에 옵션으로 쓸 예정).
