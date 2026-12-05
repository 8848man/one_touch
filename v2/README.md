# One-Touch Camera v2 (프로토타입)

Figma `원터치카메라` 디자인을 기준으로 다시 만든 v2 앱. 백엔드가 없으므로 이 프로토타입이 곧 v2 MVP다.
기존 `app/`·`sdd/`는 건드리지 않고 이 폴더 안에서만 작업한다.

| 폴더 | 내용 |
|---|---|
| [`sdd_v2/`](sdd_v2/README.md) | v2 명세 (가볍게: 범위·규칙·데이터·화면·진행 순서) |
| [`design_system/`](design_system/README.md) | `reference/` 화면에서 뽑은 색·글자·간격·컴포넌트 규칙 |
| [`app/`](app/) | Flutter 앱 "폴더쏙" (Dart 패키지 `folderssok`, 앱 ID `com.folderssok.app`, Android·iOS 코드) |

## 실행

```bash
cd v2/app
flutter pub get
flutter analyze
flutter test
flutter run            # 카메라·갤러리 저장은 실기기에서 확인
```

- 앱 ID(applicationId)는 `com.folderssok.app` (2026-11-11 확정, Play 출시 후에는 바꿀 수 없음). 이전 ID `com.onetouch.app.one_touch_camera_v2`로 설치한 테스트 앱과는 다른 앱으로 설치된다.
- 코드 생성(build_runner)은 쓰지 않는다. `pub get` 후 바로 실행된다.
- 화면 레퍼런스: 저장소 루트의 `reference/` (Figma 프레임 캡처).

## iOS 확인

Mac에서 Xcode와 CocoaPods를 설치한 뒤 `cd v2/app`, `flutter pub get`, `flutter run -d <iPhone ID>`로 실기기에서 확인한다. iOS는 파일 폴더 대신 사진 앱의 일반 앨범을 사용한다. 새 앨범은 즉시 만들어지고, 사진 이동은 대상 앨범에 추가한 뒤 원래 앨범에서 제외한다. 사진 삭제는 사진 앱의 '최근 삭제된 항목'으로 보낸다. 스마트 앨범은 편집 대상으로 가져오지 않는다.

App Store 결제를 사용하려면 App Store Connect에 비소모성 상품 `premium_lifetime`을 만들고 가격·심사를 설정해야 한다. iOS 빌드·촬영·사진 권한·구매 복원은 Mac과 iPhone에서 아직 검증이 필요하다.

## 릴리스 빌드

```powershell
cd v2
powershell -ExecutionPolicy Bypass -File tools\build_release.ps1
```

결과: `releases/folderssok-<버전>-release.apk`. 버전·이름·git 규칙은 [`AGENTS.md`](AGENTS.md)를 따른다.
