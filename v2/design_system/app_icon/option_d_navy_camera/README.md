# D안 — 네이비 카메라 + 폴더 (폴더쏙)

2026-11-11 적용. 원본 SVG 3종(`src/`)은 전달받은 그대로이고, 나머지는 여기서 만든 파생 파일이다.

| 파일 | 용도 | 원본 |
|---|---|---|
| `src/navy_rounded.svg` | 기본 모양 (둥근 사각형) | 전달본 |
| `src/navy_compact.svg` | 작은 크기용 (덜 둥근 사각형) | 전달본 |
| `src/navy_circle.svg` | 원형 | 전달본 |
| `adaptive_foreground.svg` / `_432.png` | Android 적응형 아이콘 전경. 배경 없이 그림만, 66dp 안전 영역 안 | rounded의 그림 부분 |
| `adaptive_background.svg` / `_432.png` | 적응형 아이콘 배경 (코랄 그라데이션) | 같은 그라데이션 |
| `icon_fullbleed.svg` | 모서리 없는 정사각형. 스토어·iOS가 모양을 직접 잘라 줌 | rounded |
| `android/mipmap-*/ic_launcher.png` | Android 7 이하 런처 (48~192px) | rounded |
| `android/mipmap-*/ic_launcher_round.png` | 원형 아이콘을 쓰는 런처 | circle |
| `android/mipmap-*/ic_launcher_foreground/background.png` | Android 8 이상 적응형 아이콘 | 위 두 레이어 |
| `playstore_512.png` | Play 스토어 등록용 512×512 (투명 없음) | fullbleed |
| `ios/Icon-App-*.png` | iOS 앱 아이콘 (투명 없음) | fullbleed |
| `web/Icon-192/512.png` | 웹 앱 아이콘 | rounded |
| `web/Icon-maskable-192/512.png` | 웹 마스커블 아이콘 | fullbleed |
| `favicon-16/32.png`, `favicon.ico` | 파비콘 (16·32·48) | compact |
| `preview.png` | 비교: rounded / compact / circle / 실제 런처에 보이는 적응형 영역, 아래는 16~144px | — |

다시 만들 때는 SVG를 Chromium으로 렌더링했다 (필터·그라데이션이 정확함). Inkscape나 브라우저에서 같은 크기로 내보내도 된다.
